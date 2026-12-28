### Measuring Agendas, and Positions on Agendas

Variation in agendas and positions on agendas are independently important. The former explains the kinds of issues people think are important, and the latter potentially explains 
people's positions on the issues. In this paper, we estimate variation on both these dimensions. To do this, we first estimate a supervised topic model using the bill labels from the 
Policy Agendas Project. Then within each of the topics, we estimate a model of slant using congressional speech as training data. We apply this method to transcripts and closed captions from selected news programs. We find large systematic variation in broad agendas of news media, and positions on those agendas.

### Reading the saved results

The two confusion matrices directly under `tabs/topic_model/` give 18,103/22,558
correct major labels and 9,702/12,939 correct selected minor labels. The
corresponding notebook workflow splits **chunks** after building the vocabulary
and estimates inverse document frequencies separately in each batch. Chunks
from one bill can fall on both sides. These are historical results. Keep the
notebooks and their saved outputs together for provenance. The party notebooks
also reweight test batches, and the prediction notebooks reweight new corpora.
None of these scores measures accuracy on labeled news.

For a separate whole-bill benchmark, use Python 3.11+ with pandas, scikit-learn
and joblib. Run from the project root with a new output directory outside the
checkout. The cleaned inputs are not included.

```sh
python3 scripts/05_bill_train/holdout.py /path/to/data /path/to/new-results
Rscript scripts/check_agenda.R
```

The data directory must contain `bills-out-clean.csv.gz` (one row per bill,
with unique uid, Major, Minor and clean_text) and `topic_code.csv` (code and topic_1).
The benchmark uses intact cleaned bills, removes digits and selects bigrams
and trigrams by training bill frequency alone. It omits the notebook's
procedural phrase exclusion. It saves input checksums, bill IDs,
separate stratified splits, complete pipelines and confusion matrices. Use
each pipeline on cleaned, digit-stripped text without fitting any new weights.
The split rejects repeated IDs and duplicate cleaned text. Check for related
bills before interpreting generalization.

The agenda scripts use the Republican share of the two parties' topic
frequencies, each measured relative to that party's own volume. Script 11
averages these weights over records within a show and Congress, then equally
over observed Congresses. The channel boxplot uses one score per show within
each channel, without excluding shows by score. The separate time series pools
records within each channel and Congress. It requires the historical minor-topic
files `tabs/pol_pred/pol_topic_pred_notext.csv` and
`tabs/media_pred/media_topic_pred.csv`. The three channel files with major
topic scores cannot replace those inputs. The saved show figure predates the
weighting correction and has not been recomputed.
