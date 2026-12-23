"""Export the trained model to assets/crop_model.json for offline use in the app.

Run again after retraining:  python export_model.py
"""
import json
import os

import joblib

model = joblib.load("crop_model.pkl")
scaler = joblib.load("scaler.pkl")
encoder = joblib.load("label_encoder.pkl")

trees = []
for estimator in model.estimators_:
    t = estimator.tree_
    # Branches are numbered 0, 1, 2...; leaves are numbered -1, -2, -3...
    ids, branch_nodes, leaf_nodes = {}, [], []
    for node in range(t.node_count):
        if t.children_left[node] == -1:
            leaf_nodes.append(node)
            ids[node] = -len(leaf_nodes)
        else:
            ids[node] = len(branch_nodes)
            branch_nodes.append(node)

    branches = [
        [int(t.feature[n]), float(t.threshold[n]),
         ids[int(t.children_left[n])], ids[int(t.children_right[n])]]
        for n in branch_nodes
    ]
    leaves = []
    for n in leaf_nodes:
        counts = t.value[n][0]
        total = counts.sum()
        leaf = []
        for cls, count in enumerate(counts):
            if count > 0:
                leaf += [cls, round(float(count / total), 6)]
        leaves.append(leaf)
    trees.append({"r": ids[0], "b": branches, "l": leaves})

os.makedirs("assets", exist_ok=True)
with open("assets/crop_model.json", "w") as f:
    json.dump({
        "classes": encoder.classes_.tolist(),
        "mean": scaler.mean_.tolist(),
        "scale": scaler.scale_.tolist(),
        "trees": trees,
    }, f, separators=(",", ":"))
print("Saved assets/crop_model.json")
