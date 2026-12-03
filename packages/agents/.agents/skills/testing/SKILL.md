---
name: testing
description: How to write and organise tests in the user's projects. Use this whenever writing, adding, changing, deleting or reorganising tests, setting up a tests folder, or deciding what to test, including when a feature is finished and you are tempted to add tests for it.
---

# Testing

Write less tests, each covering a lot. A small suite that checks the real behaviour is better than hundreds of tiny tests for each new files or functions.

## What to test

- Behaviour of the whole system, or of one big module, from input to final output.
- Check the important result after a whole pipeline or a large part of it.
- Leave small details alone. Do not assert every field of an object, and do not test value types, argument types or obvious mocked steps.

Rough budget: 1 pipeline test per main flow, and 1 test per big module only if it has logic worth protecting. If you are writing more than that, stop and ask whether the user wants it.

The code can be changing overtime, so old test will be deprecated, dont try to patching them if the functionality is too different or not exist any more in the code, remove the test are not useful in the codebase and/or replace them with new test that actually matter.

## Naming

- Never use the word "smoke" in test names, files or comments.
- Name tests after the behaviour: `test_batch_request_returns_one_prediction_per_item`.

## Folder structure

Mirror the source packages. Do not dump everything into one flat folder.

```
tests/
  conftest.py              shared fixtures
  pipeline/
    test_prediction_flow.py   whole flow, input to output
  inference/
    test_model_runner.py      one big module in the inference package
  data/
    test_dataset_loading.py
```

## Example

```python
# Good: runs the whole flow and checks the part that matters
def test_prediction_flow_returns_label_and_score(client, sample_image):
    response = client.post("/predict", files={"file": sample_image})
    body = response.json()
    assert response.status_code == 200
    assert body["label"] == "cat"
    assert 0 <= body["score"] <= 1

# Bad: tiny, checks types and obvious things
def test_score_is_float():
    assert isinstance(compute_score(), float)
```

## Before finishing

If you added tests, check the folder structure and delete any test that another test already covers.
