======================================
Amazon Machine Learning Customizations
======================================

----------------------------------------
Set host to value of ``PredictEndpoint``
----------------------------------------

The `Predict operation`_ makes use of an endpoint provided by other operations
in the service. The operation expects that the request will be sent to the
host specified in the ``PredictEndpoint`` parameter. An AWS client SHOULD
automatically set the host for the request to the host from the
``PredictEndpoint`` value.

.. region-begin: aws-customizations-machinelearning-customizations-service-customizations-backfill

------------------------------------
Set host to value of PredictEndpoint
------------------------------------

Customization ID: ``aws.machinelearning.predictEndpoint``

The `Predict
operation <https://docs.aws.amazon.com/machine-learning/latest/APIReference/API_Predict.html>`__
makes use of an endpoint provided by other operations in the service. The
operation expects that the request will be sent to the host specified in the
``PredictEndpoint`` parameter. An AWS client SHOULD automatically set the host
for the request to the host from the ``PredictEndpoint`` value. Without this
customization, the request goes to the endpoint that the client resolves for the
service, and ``PredictEndpoint`` is only serialized into the body.

Protocol test: ``MachinelearningPredictEndpoint``.

.. region-end: aws-customizations-machinelearning-customizations-service-customizations-backfill

.. _Predict operation: https://docs.aws.amazon.com/machine-learning/latest/APIReference/API_Predict.html
