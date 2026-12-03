---
name: docstrings
description: The docstring format for the user's Python code. Use this when the user has approved the code and you are adding docstrings or comments in the validation phase, or when the user asks to document, comment or add docstrings to functions or classes. Do not use it while still implementing.
---

# Docstrings

Write docstrings only after the user has accepted the code in the validation phase. Writing them earlier wastes effort because the code may still change.

## Format

Include only the sections that apply. Types go in backticks. Keep the summary to one line.

```python
def predict_batch(images, threshold=0.5, return_scores=True):
    """
    Run the model on a batch of images and return one prediction per image.

    Behavior
    --------
    Images are resized and normalised, then passed through the model in a
    single forward pass. Predictions below the threshold are labelled "unknown".

    Parameters
    ----------
    - images : `list[PIL.Image.Image]`
        Images to classify. Must not be empty.
    - threshold : `float`. Optional, by default 0.5
        Minimum score for a label to be accepted.
    - return_scores : `bool`. Optional, by default True
        Whether to include the score next to each label.

    Returns
    -------
    - predictions : `list[Prediction]`
        One prediction per input image, in the same order.

    Raises
    ------
    ValueError
        If `images` is empty.
    """
```

## Rules

- Required parameters use `- name : `type``. Parameters with a default add `. Optional, by default <value>`. Description goes on the next line, indented.
- Returns: `- name : `type``, description indented below. (Assumed from your template, confirm.)
- Generators use a `Yields` section: the type on its own line, description indented below.
- `Raises` lists the exception type on its own line, description indented below.
- Leave out `Parameters`, `Returns`, `Yields` or `Raises` when empty.
- Do not leave template placeholders or empty sections in the code.
