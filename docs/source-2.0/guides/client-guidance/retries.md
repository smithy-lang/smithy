(client-guidance-retries)=
# Retrying Requests

Operation requests might fail for a number of reasons that are unrelated to the
input parameters, such as a transient network issue or excessive load on the
service. This guide gives recommendations on how Smithy clients can
automatically retry failed requests in those cases, and how a robust system for
pluggable retry strategies can be implemented. The
[retry strategies](project:../../additional-specs/retry-strategies/index.rst)
specification defines the standard and adaptive retry algorithms, and
[AWS retries](project:../../aws/client-customizations/retries.rst) defines the
AWS configuration and defaults.

## Why is a retry system recommended?

If transient failures are surfaced to Smithy client users, they will likely
implement their own retry behavior. This hand-written retry behavior may not
include important risk mitigations that reduce the impact of outages.

When a service begins to degrade, clients may notice behavior changes, such as
an elevated number of server errors or connection failures. Users will naturally
want to retry these failed requests. Unfortunately, these retries have the
effect of increasing the load on the service, which may cause the service to
further degrade, resulting in even more retries.

These sorts of events are called **retry storms**, and are often the result of
poorly managed retry behavior. While there is no perfect retry behavior,
strategies will inevitably improve over time as the scale of systems grows and
new cascading failure conditions are observed. The right interface reflecting
the problem domain can make sure the right extension points are available for
future expansion.

## Retry interfaces

It is recommended to expose retry interfaces that aren't coupled to a particular
implementation or protocol. It is recommended to have a `RetryStrategy` that is
isolated from the state of individual requests alongside `RetryToken`s to
capture that state and pass it between attempts.

### Retry token

A `RetryToken` is a bundle of state that is created and passed between attempts
of a single request. It should indicate how long to wait until the next attempt,
but should allow each implementation to include whatever state they find
necessary. This could include the number of attempts that have been made, an
identifier for the request, or anything else that is necessary for the retry
strategy.

```java
public interface RetryToken {
    /**
     * @return the duration to wait until the next attempt is made.
     */
    Duration delay();
}
```

### Retry strategy

A `RetryStrategy` is where the logic of computing delays and determining if a
request should be retried lives. It encapsulates the state of a request in retry
tokens, which it creates and refreshes.

```java
public interface RetryStrategy {
    /**
     * Invoked before the first request attempt.
     *
     * <p>An initial request will be made even if a token cannot be acquired.
     * It is recommended to always return a token so that the retry strategy
     * may continue to track each request and be informed when they succeed or
     * fail.
     *
     * @param operation information about the operation that is being invoked.
     *
     * @throws TokenAcquisitionFailedException if a token cannot be acquired.
     */
    RetryToken acquireInitialToken(ApiOperation<?, ?> operation);

    /**
     * Invoked before each subsequent (non-first) request attempt.
     *
     * @param token the retry token generated prior to the most recent attempt.
     * @param failure the error that caused the attempt to fail.
     *
     * @throws IllegalArgumentException if the provided token was not issued by
     *     this strategy or the provided token was already used for a previous
     *     refresh or success call.
     *
     * @throws TokenAcquisitionFailedException if a token cannot be acquired.
     */
    RetryToken refreshRetryToken(RetryToken token, Throwable failure);

    /**
     * Invoked after an attempt succeeds.
     *
     * @param token the retry token generated prior to the most recent attempt.
     *
     * @throws IllegalArgumentException if the provided token was not issued by
     *     this strategy or the provided token was already used for a previous
     *     refresh or success call.
     */
    void recordSuccess(RetryToken token);
}
```

:::{note}

While the state of a request is intended to be included in the retry token, a
retry strategy may still need to manage some state that is shared across the
client. Be careful to ensure that access to that state is synchronized in order
to prevent race conditions.
:::

:::{admonition} TODO - Define ApiOperation
:class: note

`ApiOperation` will be defined later in a separate document. At a minimum, it
should contain the operation's ID.
:::

#### Using retry strategies

An initial retry token should be acquired at the beginning of a request, before
the first attempt is made. If an initial token cannot be acquired, the client
should still make an attempt. This initial attempt is always made because the
purpose of the retry strategy is to manage retries, not to gate access to a
service entirely.

If an attempt fails, the retry strategy is passed the retry token for the
attempt and given the exception raised by the attempt. If the retry strategy
determines that the failed attempt may be retried, it will return a refreshed
retry token to use for the next attempt. If the retry strategy determines that
the failed attempt may not be retried, it throws an exception.

If the request succeeds, the retry strategy is given the token so that it may
free up any resources it was using.

The following is a simplified example of what it looks like to use the
`RetryStrategy` interface to implement a retryable request loop.

```java
/**
 * A simplified example of what a retryable request loop looks like.
 *
 * @param operation information about the operation that is being invoked.
 * @param serializedRequest a request that has been fully serialized and is
 *     ready to send.
 *
 * @return a successful result.
 */
public Result request(ApiOperation<?, ?> operation, SerializedRequest serializedRequest) {
    // First acquire the initial retry token. If a token cannot be acquired,
    // make only one attempt without retries.
    RetryToken retryToken;
    try {
        retryToken = this.retryStrategy.acquireInitialToken(operation);
    } catch (TokenAcquisitionFailedException e) {
        return send(serializedRequest);
    }

    // Make attempts until the request succeeds or the retry strategy throws
    // an exception. Notably, each retry strategy is responsible for controlling
    // the maximum number of attempts.
    while (true) {

        // Wait for the indicated delay duration. Even the initial token may
        // include a delay.
        if (retryToken.delay() != null) {
            Thread.sleep(retryToken.delay());
        }

        Result result = null;
        try {
            result = send(serializedRequest);
        } catch (Exception e) {
            // If the request fails, attempt to refresh the retry token.
            try {
                retryToken = this.retryStrategy.refreshRetryToken(retryToken, e);
            } catch (TokenAcquisitionFailedException retryError) {
                // If the token can't be refreshed, the request fails, so the
                // original exception needs to be propagated. Logging the reason
                // the retry failed is advisable.
                throw e;
            }
        }

        // If the result was successful, inform the retry strategy. This allows
        // it to free up any resources if necessary.
        if (result != null) {
            this.retryStrategy.recordSuccess(retryToken);
            return result;
        }
    }
}
```

### Retryable errors

Request attempts can throw many different types of exceptions and it is not
reasonable to expect retry strategy implementations to be aware of them all. For
example, different HTTP clients may expose response status codes in different
ways. Beyond that, a Smithy client may not even be using HTTP as a transport. It
is therefore recommended to use an interface to standardize the information that
is relevant to retry strategies. Retry strategies can then use that information
if it is available while still attempting to handle exceptions that don't have
that information available.

In particular, exceptions should indicate:

* Whether they are safe to retry. For example, a failure to connect to the
  service or a temporary service error may be retryable while an error
  relating to invalid input or authentication failure is not retryable.
* Whether they are a throttling error. That is, whether they are an error
  returned by a service specifically to indicate that too many requests have
  been made recently. For HTTP protocols, for example, a `429` status code
  indicates this.
* Whether they are a timeout error. That is, whether the error is a result of
  the service not responding within the transport client's defined timeout
  limit. For HTTP protocols, a `504` status code could also indicate this.
* A minimum time to wait until the next request, if the service sent one. This
  is called a retry hint, and it is read by
  [retry hint sources](#client-guidance-retry-hint-sources).
  A retry strategy may choose a delay that is longer than this, but should not
  choose a delay that is shorter than this since it is information directly
  from the service. A retry strategy should also cap a retry hint, so that one
  response can't make the client wait an unbounded amount of time. If the
  client supports a timeout for the whole operation, and the delay would end
  after that timeout expires, the retry strategy should not sleep and should
  return the last error instead.

A valid retry hint on an error that might be retryable means the retry is
safe: the service is telling the client to send the request again, and when.
This matches the [idempotency rules](project:../../spec/behavior-traits.rst),
which treat a `Retry-After` header as a sign that an operation is safe to
retry, even if it isn't idempotent. A retry hint does not make an error
retryable that would otherwise not be retried, such as a client error for
invalid input. A retry hint should not change whether an error is a
throttling error, and the retry is still subject to the strategy's maximum
attempts and token bucket. A value a source can't parse is not a hint.

```java
/**
 * Provides retry-specific information about an error.
 */
public interface RetryInfo {
    /**
     * Get the decision about whether it's safe to retry the encountered error.
     *
     * <p>If the decision is {@link RetrySafety#YES}, it does not mean that a
     * retry will occur, but rather that a retry is allowed to occur.
     *
     * @return whether it's safe to retry.
     */
    RetrySafety isRetrySafe();

    /**
     * Check if the error is a throttling error.
     *
     * @return the error type.
     */
    default boolean isThrottle() {
        return false;
    }

    /**
     * Check if the error is a timeout error.
     *
     * @return the error type.
     */
    default boolean isTimeout() {
        return false;
    }

    /**
     * Get the amount of time to wait before retrying.
     *
     * @return the time to wait before retrying, or null if no hint for a
     *     retry-after was detected.
     */
    default Duration retryAfter() {
        return null;
    }

    /**
     * Whether it's safe to retry.
     */
    public enum RetrySafety {
        /**
         * Yes, it is safe to retry this error.
         */
        YES,

        /**
         * No, a retry should not be made because it isn't safe to retry.
         */
        NO,

        /**
         * Not enough information is available to determine if a retry is safe.
         */
        MAYBE
    }
}
```

Additionally, Smithy's [`error` trait](#error-trait) indicates whether an error
is the fault of the client or the server. It is highly recommended to include
this information in code-generated exception classes. It is also recommended to
allow this information to be provided for other kinds of exceptions. For
example, a 400-level status code in an HTTP response indicates a client error,
while a 500-level status code indicates a server error. This is shown below as a
separate interface since it is relevant to more than just retries.

```java
public interface ErrorInfo {
    /**
     * Indicates if a client or server is at fault for the error, if known.
     */
    ErrorFault fault();

    enum ErrorFault {
        /**
         * The client is at fault for this error (e.g., it omitted a required
         * parameter or sent an invalid request).
         */
        CLIENT,

        /**
         * The server is at fault (e.g., it was unable to connect to a
         * database, or other unexpected errors occurred).
         */
        SERVER,

        /**
         * The fault isn't necessarily client or server.
         */
        OTHER;
    }
}
```

Errors that are defined in the Smithy model should have all the properties of
`RetryInfo` statically generated or settable. For example, the following
demonstrates a modeled error and what it might look like as a generated Java
exception class.

```smithy
@httpError(429)
@error("client")
@retryable(throttling: true)
structure ThrottlingError {
    message: String
}
```

```java
public class RetryAfterException extends RuntimeException implements ErrorInfo, RetryInfo {
    private final String message;

    private Duration retryAfter = null;

    public RetryAfterException(String message) {
        super(message);
        this.message = message;
    }

    // This value is code generated based on the error trait.
    public ErrorFault fault() {
        return ErrorFault.CLIENT;
    }

    // This value is code generated based on the retryable trait. If that trait
    // is not present, this should be NO for "client" errors, and YES for
    // "server" errors when a retry hint was found or MAYBE otherwise.
    public RetrySafety isRetrySafe() {
        return RetrySafety.YES;
    }

    // This value is code generated based on the retryable trait.
    public boolean isThrottle() {
        return true;
    }

    public Duration retryAfter() {
        return this.retryAfter;
    }

    // This would be called by the deserializer when one of the client's retry
    // hint sources finds a valid hint in the response.
    public void setRetryAfter(Duration duration) {
        this.retryAfter = duration;
    }

    // This is the modeled message property.
    public String message() {
        return this.message;
    }
}
```

(client-guidance-retry-hint-sources)=
### Retry hint sources

A retry hint source reads a retry hint from a response. Different services
send retry hints in different headers, so clients should not hard-code one
header. Instead, a client should let its configuration or
[plugins](plugins.md) add and remove retry hint sources, and use the
first source that finds a valid value.

```java
/**
 * Reads a retry hint from a transport response.
 */
@FunctionalInterface
public interface RetryHintSource {
    /**
     * Read the retry hint from the response.
     *
     * @param response the response that failed.
     * @return the time to wait before retrying, or null if the response has no
     *     valid hint for this source.
     */
    Duration retryHint(HttpResponse response);
}
```

A source must treat a value it can't parse as no hint. A bad value from the
service must never make the request fail.

For HTTP protocols, clients should offer a source for the standard
[`Retry-After`](https://www.rfc-editor.org/rfc/rfc9110.html#section-10.2.3)
header. It accepts either a number of seconds or an HTTP date, and a date in
the past means no wait. An HTTP date is a time on the service's clock, so a
client should correct it for clock skew, for example by measuring it against
the response's `Date` header or applying the clock offset the client already
tracks for signing, instead of comparing it to the local clock as is.

```java
public final class RetryAfterHintSource implements RetryHintSource {
    @Override
    public Duration retryHint(HttpResponse response) {
        String value = response.headers().firstValue("retry-after");
        if (value == null) {
            return null;
        }
        value = value.strip();

        // delay-seconds is a non-negative integer. A negative number or any
        // other malformed value doesn't match and falls through to the date
        // parse below, which also fails, so the header is ignored.
        if (value.matches("[0-9]+")) {
            try {
                return Duration.ofSeconds(Long.parseLong(value));
            } catch (NumberFormatException e) {
                return null;
            }
        }

        // An HTTP-date. A date that has already passed is valid and means
        // the client can retry now, so it becomes a zero wait. For brevity,
        // this compares to the local clock; a real client should correct
        // for clock skew.
        try {
            Instant when = ZonedDateTime.parse(value, DateTimeFormatter.RFC_1123_DATE_TIME).toInstant();
            Duration wait = Duration.between(Instant.now(), when);
            return wait.isNegative() ? Duration.ZERO : wait;
        } catch (DateTimeParseException e) {
            return null;
        }
    }
}
```

A plugin can then register the source on the client's configuration:

```java
public final class RetryAfterPlugin implements ClientPlugin {
    @Override
    public ClientConfig configureClient(ClientConfig config) {
        return config.withRetryHintSource(new RetryAfterHintSource());
    }
}
```

Whether a source is on by default is up to the client. A generic Smithy client
may turn on the `Retry-After` source by default. A client for a family of
services that sends its own retry hint header can ship a source for that header
instead, and leave `Retry-After` for users to opt in to. For example, AWS SDKs
read `x-amz-retry-after` (in milliseconds) by default, and don't read
`Retry-After` unless the user turns it on.

Retry hints must reach the retry strategy no matter which component decided
that an error is retryable. For example, if a client classifies errors with a
chain of [interceptors](interceptors.md), a component that decides early that an
error is retryable must not stop retry hint sources from running.

## Retry behaviors

The most basic retry behavior is a simple loop with no delays between attempts.
This is the most likely behavior to contribute to retry storms, but a simple
delay between attempts can be just as bad because it can result in spikes of
requests from the same system.

Instead of a fixed delay, using **exponential backoff** to produce delays that
are exponentially longer each time balances the desire to get a quick success
with the desire to give the service more time to recover. In particular, making
the backoff exponential instead of linear (for example, 1->2->4->8 instead of
1->2->3->4) results in the first few attempts still happening relatively
quickly. This means that temporary issues with the network won't delay requests
much. If attempts keep failing, the exponentially increasing backoff gives a
struggling service more time to recover.

Exponential backoff doesn't solve all problems. If a large number of clients
make a request at the same time, the service might struggle to respond to any of
them. If they all retry at the same time, this might make the problem worse.
Exponential backoff does not prevent this since all the clients will be using
it, and so the problem will re-occur. To solve this problem, we add a random
factor to the delay known as **jitter**. This results in a smoother load,
preventing another flood of requests and making it easier for the service to
recover.

The combination of these strategies is known as **exponential backoff with
jitter**, and is relatively common.

More advanced retry behavior may be implemented by using a
[token bucket](https://en.wikipedia.org/wiki/Token_bucket) on top of exponential
backoff with jitter to dynamically adjust retry behavior in response to changing
service conditions.

In short: if an attempt fails, a retry is only performed if a whole token can be
removed from the bucket. If an attempt succeeds, a fraction of a token is put
into the bucket. When the bucket is empty, no retries will be performed. This
means that the total number of requests to a service will drop significantly as
the service degrades, improving its ability to recover. The bucket fills back up
as the service failure rate goes down, once again allowing retries to be
performed. In AWS SDKs, this is how the `standard` retry mode works.

These are only a few possible retry behaviors a client may have, but they
demonstrate some of the potential needs of a retry system.

### Example retry strategy

The following is an example retry strategy that implements exponential backoff
with jitter alongside a token bucket. This strategy has a reduced cost for
throttling errors as they indicate that the service is actively managing
retries.

Aside from delay, the retry token also tracks the number of attempts that have
been made as well as if the operation is a long-polling operation. The attempt
count is necessary because this strategy imposes a maximum attempt count, and
also because the delay is calculated in part based on how many attempts have
been made.

For long-polling operations, the strategy will sleep if the bucket is found
to be empty.

```java
public record AwsStandardRetryToken(
        int attempts,
        Duration delay,
        boolean isLongPoll
) implements RetryToken {
}
```

```java
public final class AwsStandardRetryStrategy implements RetryStrategy {
    // These values are not prescriptive. They are static in this example for the
    // sake of simplicity, but making them configurable is ideal.
    private static final int RETRY_COST = 14;
    private static final int THROTTLING_RETRY_COST = 5;
    private static final int SUCCESS_REFUND = 1;

    private static final int MAX_ATTEMPTS = 5;
    private static final int MAX_BACKOFF = 20;
    private static final Duration MAX_RETRY_HINT = Duration.ofSeconds(60);
    private static final int MAX_CAPACITY = 500;

    // The token bucket is integrated into this retry strategy in this example,
    // but in a real client it may be better to have it be its own type so
    // that it can be shared, and so that managing concurrency is simpler.
    private int tokens = MAX_CAPACITY;

    // Be careful to consider concurrency when designing retry strategies.
    // When there are multiple threads accessing the token bucket, proper
    // synchronization is essential to prevent race conditions.
    private final Object tokensLock = new Object();

    @Override
    public RetryToken acquireInitialToken(ApiOperation<?, ?> operation) {
        // This returns successfully even if the token bucket is empty. This is
        // because an initial attempt will always be performed anyway, and
        // returning successfully here will ensure that the retry strategy is
        // checked if that initial attempt fails. By that point, the token bucket
        // may no longer be empty.
        boolean isLongPoll = operation.schema().hasTrait(TraitKey.get(LongPollTrait.class));
        return new AwsStandardRetryToken(0, null, isLongPoll);
    }

    @Override
    public RetryToken refreshRetryToken(RetryToken token, Throwable failure) {
        // First, ensure that the provided token is of the correct type.
        if (!(token instanceof AwsStandardRetryToken standardToken)) {
            throw new IllegalArgumentException("Invalid token provided for refresh.");
        }

        // Next, check to see if the maximum number of attempts has already
        // been exceeded.
        if (standardToken.attempts >= MAX_ATTEMPTS) {
            throw new TokenAcquisitionFailedException("Max attempts exhausted.");
        }

        // Examine the exception thrown by the operation to determine an
        // appropriate delay, if any.
        return switch (failure) {
            // If the exception thrown by the operation includes retryability
            // information, use that to inform retry behavior.
            case RetryInfo retryInfo when retryInfo.isRetrySafe() != RetrySafety.NO -> {
                var resultToken = backoff(standardToken, retryInfo.retryAfter(), retryInfo.isThrottle());
                payForRetry(retryInfo.isThrottle(), resultToken);
                yield resultToken;
            }

            // If the exception does not have retry info, but does have more
            // general error info, that can also be used. This assumes that
            // a server error is likely retryable and that a client error
            // likely is not.
            case ErrorInfo errorInfo when errorInfo.fault() == ErrorFault.SERVER -> {
                var resultToken = backoff(standardToken);
                payForRetry(false, resultToken);
                yield resultToken;
            }
            default -> throw new TokenAcquisitionFailedException("Exception not retryable.");
        };
    }

    /**
     * Consumes tokens to "pay" for a retry.
     *
     * @param isThrottle whether the retry is in response to a throttling error,
     *     which will require fewer tokens.
     * @param resultCandidate The candidate RetryToken that needs to be paid for.
     *
     * @throws TokenAcquisitionFailedException if there are not enough tokens
     *     in the bucket to pay for the retry.
     */
    private void payForRetry(boolean isThrottle, AwsStandardRetryToken resultCandidate) {
        int cost = isThrottle ? THROTTLING_RETRY_COST : RETRY_COST;
        if (!consumeTokens(cost)) {
            if (resultCandidate.isLongPoll) {
                // Include a delay for a long-poll operation even if there will
                // be no more attempts.
                try {
                    Thread.sleep(resultCandidate.delay());
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            }
            throw new TokenAcquisitionFailedException("Token bucket exhausted.");
        }
    }

    /**
     * Attempts to consume a specified amount of tokens.
     *
     * @param cost The amount of tokens to attempt to consume.
     * @return Returns whether the tokens were able to be consumed.
     */
    private boolean consumeTokens(int cost) {
        synchronized (tokensLock) {
            if (this.tokens < cost) {
                return false;
            }

            this.tokens -= cost;
            return true;
        }
    }

    /**
     * Computes a backoff with exponential backoff and jitter, capped at 20 seconds.
     *
     * @param token the previous token.
     */
    private AwsStandardRetryToken backoff(AwsStandardRetryToken token) {
        return new AwsStandardRetryToken(
            token.attempts + 1, computeDelay(token.attempts, false), token.isLongPoll);
    }

    /**
     * Computes a backoff with exponential backoff and jitter, capped at 20 seconds.
     *
     * @param token the previous token.
     * @param isThrottle whether the triggering error was a throttle.
     * @param suggested the delay suggested by the service, which will serve as
     *     the minimum delay, capped at MAX_RETRY_HINT.
     */
    private AwsStandardRetryToken backoff(AwsStandardRetryToken token, Duration suggested, boolean isThrottle) {
        // Compute the backoff as normal. If it is longer than the suggested
        // backoff from the service, use it. Otherwise, use the suggested
        // backoff, capped so one response can't stall the client.
        Duration finalDelay = computeDelay(token.attempts, isThrottle);
        if (suggested != null && finalDelay.toMillis() < suggested.toMillis()) {
            finalDelay = suggested.compareTo(MAX_RETRY_HINT) > 0 ? MAX_RETRY_HINT : suggested;
        }
        return new AwsStandardRetryToken(token.attempts + 1, finalDelay, token.isLongPoll);
    }

    /**
     * Computes the delay with exponential backoff and jitter, capped at 20 seconds.
     *
     * @param attempts the number of attempts made so far.
     * @param isThrottle whether the triggering error was a throttle.
     * @return the computed delay duration.
     */
    private Duration computeDelay(int attempts, boolean isThrottle) {
        // First compute the exponential backoff.
        double backoff = Math.pow(2, attempts);

        // Try to recover faster from non-throttling errors.
        if (!isThrottle) {
            backoff = backoff * 0.05;
        }

        // Next, cap it at 20 seconds.
        backoff = Math.min(backoff, MAX_BACKOFF);

        // Finally, add jitter and expand to milliseconds.
        double backoffMillis = Math.random() * backoff * 1000;
        return Duration.ofMillis((long) backoffMillis);
    }

    @Override
    public void recordSuccess(RetryToken token) {
        synchronized (tokensLock) {
            // When a successful request is made, refill the token bucket unless it
            // is already at maximum capacity.
            if (this.tokens <= MAX_CAPACITY - SUCCESS_REFUND) {
                this.tokens += SUCCESS_REFUND;
            }
        }
    }
}
```
