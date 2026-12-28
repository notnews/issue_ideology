"""Evaluate whole bills from the cleaned, one-row-per-bill input."""

import argparse
import hashlib
from pathlib import Path

import joblib
import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics import confusion_matrix
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.svm import LinearSVC


def split_bills(bills, target):
    ids = bills.index
    if ids.hasnans or not ids.is_unique or bills[target].isna().any():
        raise ValueError("Expected one labeled row per bill")
    if bills.clean_text.str.split().str.join(" ").duplicated().any():
        raise ValueError("Resolve duplicate cleaned texts before splitting")
    return train_test_split(
        bills, test_size=0.2, random_state=42, stratify=bills[target]
    )


def evaluate(bills, target, out):
    train, test = split_bills(bills, target)
    for name, frame in (("train", train), ("test", test)):
        frame[[target]].to_csv(out / f"{target}_{name}.csv", index_label="uid")
    model = make_pipeline(
        TfidfVectorizer(ngram_range=(2, 3), min_df=10, max_df=5000),
        LinearSVC(random_state=42),
    )
    model.fit(train.clean_text, train[target])
    joblib.dump(model, out / f"{target}.joblib")
    labels = model.classes_
    if not set(test[target]).issubset(labels):
        raise ValueError("A test class has no training bills")
    predictions = model.predict(test.clean_text)
    matrix = confusion_matrix(test[target], predictions, labels=labels)
    pd.DataFrame(matrix, index=labels, columns=labels).to_csv(
        out / f"{target}_confusion.csv", index_label="actual"
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("data", type=Path)
    parser.add_argument("out", type=Path)
    args = parser.parse_args()
    source = args.data / "bills-out-clean.csv.gz"
    codes = args.data / "topic_code.csv"
    bills = pd.read_csv(
        source,
        index_col="uid",
        dtype={"uid": str},
        usecols=["uid", "Major", "Minor", "clean_text"],
    )
    topics = pd.read_csv(codes)
    selected = topics.loc[topics.topic_1 == 1, "code"]
    bills["clean_text"] = bills.clean_text.str.replace(r"\d+", "", regex=True)
    if bills.clean_text.fillna("").str.strip().eq("").any():
        raise ValueError("Missing bill text")
    minor = bills.loc[bills.Minor.isin(selected)]
    args.out.mkdir()
    with (args.out / "inputs.sha256").open("w") as log:
        for path in (source, codes):
            with path.open("rb") as stream:
                digest = hashlib.file_digest(stream, "sha256")
            print(digest.hexdigest(), path.name, file=log)
    evaluate(bills, "Major", args.out)
    evaluate(minor, "Minor", args.out)


if __name__ == "__main__":
    main()
