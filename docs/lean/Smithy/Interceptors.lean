/-
Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
SPDX-License-Identifier: Apache-2.0
-/
import Std

/-!
# Smithy interceptor reference model

Run `lake build` from `docs/lean` to check the model with the pinned toolchain.

The model describes hook order and the flow of outputs and errors. It treats
transport values as SDK inputs and uses the standard `Except` type for the
current result. SDKs supply the retry decision, including whether retries are
available when the initial retry token is unavailable. The model covers finite
executions and synchronous wrapper composition.
-/

namespace Smithy.Interceptors

variable {ι ε α : Type}

/--
The hook names from [Hook sequence][sequence], [modifyBeforeCall][call], and
[Call wrappers][wrappers].

[sequence]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#hook-sequence
[call]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#modifybeforecall
[wrappers]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#call-wrappers
-/
inductive Hook where
  /-- Adjusts call configuration before resolving the wrapper chain. -/
  | modifyBeforeCall
  /-- Wraps a continuation that can start or delegate an execution. -/
  | interceptCall
  /-- Observes the input supplied to an execution. -/
  | readBeforeExecution
  /-- Can replace the input that will be serialized. -/
  | modifyBeforeSerialization
  /-- Observes the input selected for serialization. -/
  | readBeforeSerialization
  /-- Observes the transport request produced by serialization. -/
  | readAfterSerialization
  /-- Can replace the transport request before the first attempt. -/
  | modifyBeforeRetryLoop
  /-- Observes the start of an attempt. -/
  | readBeforeAttempt
  /-- Can replace the request before signing. -/
  | modifyBeforeSigning
  /-- Observes the request selected for signing. -/
  | readBeforeSigning
  /-- Observes the signed request. -/
  | readAfterSigning
  /-- Can replace the request before transmission. -/
  | modifyBeforeTransmit
  /-- Observes the request selected for transmission. -/
  | readBeforeTransmit
  /-- Observes the response received from the transport. -/
  | readAfterTransmit
  /-- Can replace the response before deserialization. -/
  | modifyBeforeDeserialization
  /-- Observes the response selected for deserialization. -/
  | readBeforeDeserialization
  /-- Observes the output or error from deserialization. -/
  | readAfterDeserialization
  /-- Can replace the attempt result before retry is considered. -/
  | modifyBeforeAttemptCompletion
  /-- Observes attempt completion before the retry decision. -/
  | readAfterAttempt
  /-- Can replace the result of the whole execution. -/
  | modifyBeforeCompletion
  /-- Observes execution completion before the result is returned. -/
  | readAfterExecution
deriving DecidableEq, Repr

/-- A hook or an operation between hooks. -/
inductive Stage where
  /-- Invokes one interceptor hook chain. -/
  | hook (hook : Hook)
  /-- Produces the transport request from the operation input. -/
  | serialize
  /-- Signs the request for this attempt. -/
  | sign
  /-- Sends the request and receives a transport response. -/
  | transmit
  /-- Produces an output or error from the transport response. -/
  | deserialize
deriving DecidableEq, Repr

/--
Execution stages that run once, before any attempts. See [Hook sequence][sequence],
from `readBeforeExecution` through `modifyBeforeRetryLoop`.

[sequence]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#hook-sequence
-/
def beforeRetryLoop : List Stage :=
  [.hook .readBeforeExecution, .hook .modifyBeforeSerialization, .hook .readBeforeSerialization,
    .serialize, .hook .readAfterSerialization, .hook .modifyBeforeRetryLoop]

/--
Stages repeated for each attempt before deserialization begins. See [Hook sequence][sequence],
from `readBeforeAttempt` through `readBeforeDeserialization`.

[sequence]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#hook-sequence
-/
def beforeDeserialization : List Stage :=
  [.hook .readBeforeAttempt, .hook .modifyBeforeSigning, .hook .readBeforeSigning, .sign,
    .hook .readAfterSigning, .hook .modifyBeforeTransmit, .hook .readBeforeTransmit, .transmit,
    .hook .readAfterTransmit, .hook .modifyBeforeDeserialization, .hook .readBeforeDeserialization]

/-- The result of running an immutable hook chain. -/
structure ReadReport (ι ε : Type) where
  /-- Interceptors in invocation order. -/
  invoked : List ι
  /-- The error that replaces the current result, if any interceptor threw. -/
  primaryError : Option ε
  /-- Earlier errors in the order in which the interceptors threw them. -/
  earlierErrors : List ε
deriving DecidableEq, Repr

/--
Runs every interceptor in the supplied order. The last error is primary.
Earlier errors are available for suppression or diagnostics.

See [Error accumulation][errors] and [Execution order][order].

[errors]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#error-accumulation
[order]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#execution-order
-/
def runReadChain (interceptors : List ι) (read : ι → Option ε) : ReadReport ι ε :=
  let errors := interceptors.filterMap read
  ⟨interceptors, errors.getLast?, errors.dropLast⟩

/--
Feeds each returned value to the next interceptor. A throw stops the chain.
See [Error accumulation][errors] and [Interceptor interface][interface].

[errors]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#error-accumulation
[interface]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#interceptor-interface
-/
def runModifyChain (modify : ι → α → Except ε α) :
    List ι → α → List ι × Except ε α
  | [], value => ([], .ok value)
  | interceptor :: rest, value =>
    match modify interceptor value with
    | .error error => ([interceptor], .error error)
    | .ok updated =>
      let (invoked, result) := runModifyChain modify rest updated
      (interceptor :: invoked, result)

theorem runReadChain_invoked (interceptors : List ι) (read : ι → Option ε) :
    (runReadChain interceptors read).invoked = interceptors := rfl

theorem runModifyChain_error (modify : ι → α → Except ε α)
    (first : ι) (rest : List ι) (value : α) (error : ε)
    (failed : modify first value = .error error) :
    runModifyChain modify (first :: rest) value = ([first], .error error) := by
  simp [runModifyChain, failed]

/-- A wrapper can call its continuation zero or more times and pass a new input. -/
abbrev Wrapper (Input Result : Type) := (Input → Result) → Input → Result

/--
Composes wrappers around an execution, starting with the first registered
wrapper. See [Call wrappers][wrappers] and [Execution order][order].

[wrappers]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#call-wrappers
[order]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#execution-order
-/
def wrapCall {Input Result : Type}
    (wrappers : List (Wrapper Input Result)) (execute : Input → Result) : Input → Result :=
  wrappers.foldr (fun wrapper next => wrapper next) execute

theorem wrapCall_cons {Input Result : Type}
    (first : Wrapper Input Result) (rest : List (Wrapper Input Result))
    (execute : Input → Result) :
    wrapCall (first :: rest) execute = first (wrapCall rest execute) := rfl

/--
The effects of the two hook chains at a completion boundary. A mutable hook's
throw becomes an error result. An immutable hook chain can report a new
error after observing that result.

See [Control flow][flow] for how a failure moves between completion hooks and
[Hook input types][inputs] for the current result they receive.

[flow]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#control-flow
[inputs]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#hook-input-types
-/
structure Completion (ε α : Type) where
  /-- The result produced by the mutable completion hook chain. -/
  modify : Except ε α → Except ε α := id
  /-- An error from the immutable chain that observed the modified result. -/
  read : Except ε α → Option ε := fun _ => none

private def withObservedError (result : Except ε α) (error : Option ε) : Except ε α :=
  match error with
  | some failure => .error failure
  | none => result

private def complete (hooks : Completion ε α) (incoming : Except ε α) :
    Except ε α × Except ε α :=
  let updated := hooks.modify incoming
  (updated, withObservedError updated (hooks.read updated))

/-- The results supplied by an SDK or a scenario for one attempt. -/
structure Attempt (ε α : Type) where
  /-- An error that prevents the attempt from reaching deserialization. -/
  earlyError : Stage → Option ε := fun _ => none
  /-- The result if the attempt reaches deserialization. -/
  deserialization : Except ε α
  /-- An error from the hook chain that observes the deserialization result. -/
  afterDeserialization : Except ε α → Option ε := fun _ => none
  /-- The effects of the attempt-completion hook chains. -/
  completion : Completion ε α := {}
  /-- The SDK's retry decision for the error left by attempt completion. -/
  retry : ε → Bool := fun _ => false

/-- Observable events before execution completion. -/
inductive PipelineEvent (ε α : Type) where
  /-- Entry to a stage, even if it fails. -/
  | stage (stage : Stage)
  /-- Invocation of an attempt-completion hook with its current result. -/
  | attemptCompletion (hook : Hook) (incoming : Except ε α)
  /-- Whether this failure leads to another attempt in the trace. -/
  | retry (admitted : Bool)
deriving Repr

private def runStages (fail : Stage → Option ε) :
    List Stage → List (PipelineEvent ε α) × Option ε
  | [] => ([], none)
  | stage :: rest =>
    match fail stage with
    | some error => ([.stage stage], some error)
    | none =>
      let (later, error) := runStages fail rest
      (.stage stage :: later, error)

/--
Completes an attempt with the final result from its pipeline. A
deserialization error is observable before attempt completion.

See `readAfterDeserialization` in [Hook sequence][sequence] and the attempt
failure rule in [Control flow][flow].

[sequence]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#hook-sequence
[flow]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#control-flow
-/
def runAttempt (attempt : Attempt ε α) :
    List (PipelineEvent ε α) × Except ε α :=
  let (events, earlyError) := runStages attempt.earlyError beforeDeserialization
  let (events, incoming) : List (PipelineEvent ε α) × Except ε α :=
    match earlyError with
    | some error => (events, .error error)
    | none =>
      (events ++ [.stage .deserialize, .stage (.hook .readAfterDeserialization)],
        withObservedError attempt.deserialization
          (attempt.afterDeserialization attempt.deserialization))
  let (updated, result) := complete attempt.completion incoming
  (events ++ [.attemptCompletion .modifyBeforeAttemptCompletion incoming,
              .attemptCompletion .readAfterAttempt updated], result)

private def mayRetry (decideRetry : ε → Bool) : Except ε α → Bool
  | .ok _ => false
  | .error error => decideRetry error

private def endAttempts (report : List (PipelineEvent ε α) × Except ε α) :
    List (PipelineEvent ε α) × Except ε α :=
  match report.2 with
  | .ok _ => report
  | .error _ => (report.1 ++ [.retry false], report.2)

/--
Runs the finite sequence of available attempts. The retry decision uses the
outcome after both attempt-completion hooks.

See the retry decision in [Control flow][flow] and the strategy guidance in
[Using retry strategies][retry].

[flow]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#control-flow
[retry]: https://smithy.io/2.0/guides/client-guidance/retries.html#using-retry-strategies
-/
def runAttempts (retriesAvailable : Bool) :
    List (Attempt ε α) → Attempt ε α → List (PipelineEvent ε α) × Except ε α
  | [], first => endAttempts (runAttempt first)
  | next :: rest, first =>
    let current := runAttempt first
    if retriesAvailable && mayRetry first.retry current.2 then
      let following := runAttempts retriesAvailable rest next
      (current.1 ++ [.retry true] ++ following.1, following.2)
    else
      endAttempts current

/--
A delegated execution. A request made without an initial retry token has
`retriesAvailable` set to false.

See [Call wrappers][wrappers] for delegation and [Using retry strategies][retry]
for the single attempt without an initial token.

[wrappers]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#call-wrappers
[retry]: https://smithy.io/2.0/guides/client-guidance/retries.html#using-retry-strategies
-/
structure Execution (ε α : Type) where
  /-- An error in a stage before the first attempt. -/
  preludeError : Stage → Option ε := fun _ => none
  /-- The attempt to run if the prelude succeeds. -/
  firstAttempt : Attempt ε α
  /-- The attempts available after the first, in retry order. -/
  remainingAttempts : List (Attempt ε α) := []
  /-- Whether the execution may make any retries. -/
  retriesAvailable : Bool := true
  /-- The effects of the execution-completion hook chains. -/
  completion : Completion ε α := {}

/-- Completion is outside the attempt loop, including after a prelude error. -/
inductive Event (ε α : Type) where
  /-- An event from before execution completion. -/
  | pipeline (event : PipelineEvent ε α)
  /-- Invocation of an execution-completion hook with its current result. -/
  | executionCompletion (hook : Hook) (incoming : Except ε α)
  /-- The outcome returned to the caller or enclosing wrapper. -/
  | result (outcome : Except ε α)
deriving Repr

/--
Runs a delegated execution and reports its final output or error. See the
pre-attempt failure and execution-completion rules in [Control flow][flow].

[flow]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#control-flow
-/
def executionTrace (execution : Execution ε α) : List (Event ε α) :=
  let (before, error) := runStages execution.preludeError beforeRetryLoop
  let (events, incoming) : List (PipelineEvent ε α) × Except ε α :=
    match error with
    | some failure => (before, .error failure)
    | none =>
      let (attempts, result) :=
        runAttempts execution.retriesAvailable execution.remainingAttempts execution.firstAttempt
      (before ++ attempts, result)
  let (updated, result) := complete execution.completion incoming
  events.map Event.pipeline ++
    [.executionCompletion .modifyBeforeCompletion incoming,
     .executionCompletion .readAfterExecution updated, .result result]

/-- Selects the execution-completion hooks in trace order. -/
def executionCompletionHooks (events : List (Event ε α)) : List Hook :=
  events.filterMap fun
    | .executionCompletion hook _ => some hook
    | _ => none

private theorem executionCompletionHooks_map_pipeline (events : List (PipelineEvent ε α)) :
    executionCompletionHooks (events.map Event.pipeline) = [] := by
  induction events with
  | nil => rfl
  | cons event rest ih =>
    simp [executionCompletionHooks] at ih ⊢

/--
Every modeled execution runs its two execution-completion hooks once, in order,
regardless of how many attempts, failures, or recoveries it encounters.

See the execution-completion rule in [Control flow][flow].

[flow]: https://smithy.io/2.0/guides/client-guidance/interceptors.html#control-flow
-/
theorem execution_completes_exactly_once (execution : Execution ε α) :
    executionCompletionHooks (executionTrace execution) =
      [.modifyBeforeCompletion, .readAfterExecution] := by
  unfold executionTrace
  simp only [executionCompletionHooks, List.filterMap_append, List.filterMap_cons, List.filterMap_nil]
  rw [← executionCompletionHooks, executionCompletionHooks_map_pipeline]
  rfl

/--
The replies from three `readBeforeTransmit` interceptors in registration order.
An entry of `some error` represents a throw, while `none` represents a normal
return.
-/
def readBeforeTransmitCase : List (Option Nat) :=
  [some 0, none, some 2]

/-- The invocation order and errors computed for `readBeforeTransmitCase`. -/
def expectedReadBeforeTransmit : ReadReport Nat Nat :=
  runReadChain (List.range readBeforeTransmitCase.length) fun id =>
    (readBeforeTransmitCase[id]?).join

#eval expectedReadBeforeTransmit

example : expectedReadBeforeTransmit =
    ⟨[0, 1, 2], some 2, [0]⟩ := by decide

/-- The inputs the shared execution cases ask an SDK to arrange. -/
structure ExecutionCase where
  /-- An error from `readBeforeSerialization`, if any. -/
  beforeSerializationError : Option Nat := none
  /-- An error from `readBeforeTransmit` on the first attempt, if any. -/
  firstBeforeTransmitError : Option Nat := none
  /-- Whether the retry strategy grants a single retry. -/
  grantRetry : Bool := false
  /-- The error raised by `modifyBeforeCompletion`, if it replaces the result. -/
  replacementError : Option Nat := none
  /-- The output of a response that reaches deserialization. -/
  responseOutput : Nat := 9

/-- Runs a shared case through the reference model. -/
def ExecutionCase.trace (scenario : ExecutionCase) : List (Event Nat Nat) :=
  executionTrace {
    preludeError := fun
      | .hook .readBeforeSerialization => scenario.beforeSerializationError
      | _ => none
    firstAttempt := {
      earlyError := fun
        | .hook .readBeforeTransmit => scenario.firstBeforeTransmitError
        | _ => none
      deserialization := .ok scenario.responseOutput
      retry := fun _ => scenario.grantRetry
    }
    remainingAttempts := [{ deserialization := .ok scenario.responseOutput }]
    completion := {
      modify := fun result => withObservedError result scenario.replacementError
    }
  }

/-- A failure before the first attempt, with no attempt-completion hooks. -/
def beforeFirstAttemptCase : ExecutionCase :=
  { beforeSerializationError := some 1 }

/-- The first attempt fails before transmission, and a retry succeeds. -/
def retryGrantedCase : ExecutionCase :=
  { firstBeforeTransmitError := some 1, grantRetry := true }

/-- The first attempt fails before transmission, and a retry is denied. -/
def retryDeniedCase : ExecutionCase :=
  { retryGrantedCase with grantRetry := false }

/-- Execution completion replaces the original failure with a new error. -/
def completionReplacesErrorCase : ExecutionCase :=
  { beforeFirstAttemptCase with replacementError := some 2 }

/-- The names and inputs of the shared execution cases. -/
def sharedExecutionCases : List (String × ExecutionCase) :=
  [("before-first-attempt", beforeFirstAttemptCase),
    ("retry-granted", retryGrantedCase),
    ("retry-denied", retryDeniedCase),
    ("completion-replaces-error", completionReplacesErrorCase)]

/-- The part of an execution trace observed by the shared cases. -/
def sharedExecutionEvents (trace : List (Event Nat Nat)) : List (Event Nat Nat) :=
  trace.filter fun
    | .pipeline (.stage (.hook .readBeforeSerialization))
    | .pipeline (.stage (.hook .readBeforeAttempt))
    | .pipeline (.stage (.hook .readBeforeTransmit))
    | .pipeline (.stage .transmit)
    | .pipeline (.attemptCompletion _ _)
    | .pipeline (.retry _)
    | .executionCompletion _ _
    | .result _ => true
    | _ => false

example : sharedExecutionEvents beforeFirstAttemptCase.trace =
    [.pipeline (.stage (.hook .readBeforeSerialization)),
      .executionCompletion .modifyBeforeCompletion (.error 1),
      .executionCompletion .readAfterExecution (.error 1),
      .result (.error 1)] := rfl

example : sharedExecutionEvents retryGrantedCase.trace =
    [.pipeline (.stage (.hook .readBeforeSerialization)),
      .pipeline (.stage (.hook .readBeforeAttempt)),
      .pipeline (.stage (.hook .readBeforeTransmit)),
      .pipeline (.attemptCompletion .modifyBeforeAttemptCompletion (.error 1)),
      .pipeline (.attemptCompletion .readAfterAttempt (.error 1)),
      .pipeline (.retry true),
      .pipeline (.stage (.hook .readBeforeAttempt)),
      .pipeline (.stage (.hook .readBeforeTransmit)),
      .pipeline (.stage .transmit),
      .pipeline (.attemptCompletion .modifyBeforeAttemptCompletion (.ok 9)),
      .pipeline (.attemptCompletion .readAfterAttempt (.ok 9)),
      .executionCompletion .modifyBeforeCompletion (.ok 9),
      .executionCompletion .readAfterExecution (.ok 9),
      .result (.ok 9)] := rfl

example : sharedExecutionEvents retryDeniedCase.trace =
    [.pipeline (.stage (.hook .readBeforeSerialization)),
      .pipeline (.stage (.hook .readBeforeAttempt)),
      .pipeline (.stage (.hook .readBeforeTransmit)),
      .pipeline (.attemptCompletion .modifyBeforeAttemptCompletion (.error 1)),
      .pipeline (.attemptCompletion .readAfterAttempt (.error 1)),
      .pipeline (.retry false),
      .executionCompletion .modifyBeforeCompletion (.error 1),
      .executionCompletion .readAfterExecution (.error 1),
      .result (.error 1)] := rfl

example : sharedExecutionEvents completionReplacesErrorCase.trace =
    [.pipeline (.stage (.hook .readBeforeSerialization)),
      .executionCompletion .modifyBeforeCompletion (.error 1),
      .executionCompletion .readAfterExecution (.error 2),
      .result (.error 2)] := rfl

example (execute : Nat → Nat) : wrapCall [fun _ _ => 3] execute 0 = 3 := rfl

-- The observer receives a deserialization error before the attempt completes.
example : (runAttempt (α := Nat) {
      deserialization := .error 1
      afterDeserialization := fun
        | .error 1 => some 2
        | _ => none
    }).2 = .error 2 := rfl

-- Recovery in attempt completion wins over a strategy that would retry an error.
example : (runAttempts true [{ deserialization := .ok 9 }] {
      deserialization := .error 1
      completion := { modify := fun _ => .ok 4 }
      retry := fun _ => true
    }).2 = .ok 4 := rfl

end Smithy.Interceptors
