"""Exercise the split and output contract without fitting a classifier."""

import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import holdout
import pandas as pd


class TestHoldout(unittest.TestCase):
    def test_repeated_ids_or_text(self):
        bills = pd.DataFrame(
            {"Major": [1, 1], "clean_text": ["a", "b"]}, index=["x", "x"]
        )
        with self.assertRaisesRegex(ValueError, "one labeled row"):
            holdout.split_bills(bills, "Major")
        bills.index = ["x", "y"]
        bills["clean_text"] = ["a b", "a  b"]
        with self.assertRaisesRegex(ValueError, "duplicate cleaned"):
            holdout.split_bills(bills, "Major")

    def test_disjoint_bills(self):
        bills = pd.DataFrame(
            {
                "Major": [1, 2] * 10,
                "Minor": [101, 201] * 10,
                "clean_text": [f"bill {chr(65+i)}" for i in range(20)],
            }
        )
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp)
            for target in ("Major", "Minor"):
                with (
                    patch("holdout.make_pipeline") as pipeline,
                    patch("holdout.joblib.dump") as dump,
                ):
                    model = pipeline.return_value
                    labels = sorted(bills[target].unique())
                    model.classes_ = labels
                    model.predict.return_value = [labels[0]] * 4
                    holdout.evaluate(bills, target, out)
                    path = out / f"{target}.joblib"
                    dump.assert_called_once_with(model, path)
                    train = pd.read_csv(out / f"{target}_train.csv")
                    test = pd.read_csv(out / f"{target}_test.csv")
                    self.assertFalse(set(train.uid) & set(test.uid))
                    self.assertEqual(len(train), 16)
                    self.assertEqual(len(test), 4)
                    self.assertEqual(
                        list(model.fit.call_args.args[0].index),
                        list(train.uid),
                    )
                    self.assertEqual(
                        list(model.predict.call_args.args[0].index),
                        list(test.uid),
                    )
                    csv = out / f"{target}_confusion.csv"
                    matrix = pd.read_csv(csv, index_col=0)
                    expected = [[2, 0], [2, 0]]
                    self.assertEqual(matrix.values.tolist(), expected)
