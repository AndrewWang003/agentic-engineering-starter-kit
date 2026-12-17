# Labels

Labels used by the issue and pull request templates. Work status lives in
the GitHub Projects Status field, not in labels. Issue form dropdowns do not
apply labels, so set size and model labels by hand.

Create them once per repository, after the user approves it:

```
gh label create type:feature --color 1D76DB --description "New behaviour with an approved spec"
gh label create type:bug --color D73A4A --description "Behaviour differs from the spec"
gh label create type:change --color 5319E7 --description "Direction change; docs first"
gh label create type:chore --color C5DEF5 --description "Maintenance with no behaviour change"
gh label create type:routing --color BFD4F2 --description "Change to which agent or model handles work"
gh label create size:S --color C2E0C6 --description "Small"
gh label create size:M --color FEF2C0 --description "Medium"
gh label create size:L --color F9D0C4 --description "Large"
gh label create model:light --color EDEDED --description "Light model is enough"
gh label create model:std --color D4C5F9 --description "Standard model"
gh label create model:hard --color 8A63D2 --description "Strongest model"
gh label create ui --color 0E8A16 --description "Changes the user interface"
gh label create needs-you --color B60205 --description "Waiting on the project owner"
gh label create known-failure --color 000000 --description "Listed known failure, not a regression"
```
