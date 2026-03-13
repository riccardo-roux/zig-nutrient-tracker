# Zig Nutrient Tracker
A CLI nutrient tracker built using Zig

## Features
* vitamins
* minerals
* macros
* plant toxins (like oxalates)
* RDIs and TULs
* other data like choline
* clearly treat EPA/DHA/DPA differently from ALA
* clearly treat retinol differently from beta-carotene or other vitamin A precursors
* *clearly treat heme iron differently from non-heme iron* (**TODO**)
* *clearly treat K1 differently from K2 iron* (**TODO**)

## Usage
### Display list of foods
No argument to pass

### Display the full analysis of the foods specified in the given file
Pass the file as argument

Here is the file format :
```
age|genderData|proneToKidneyStones|weight
foodCategory|foodDescription|amount
foodCategory|foodDescription|amount
foodCategory|foodDescription|amount
foodCategory|foodDescription|amount
foodCategory|foodDescription|amount
foodCategory|foodDescription|amount
...
```
there can be whitespaces everywhere between the fields (after or before |, and before or after the whole line)

with :
* `age` in years (decimal)
* `genderData` being either `male`, `female`, `pregnantFemale` or `lactatingFemale`
* `proneToKidneyStones` being either `true` or `false`
* `weight` being the weight in kg (unsigned integer or `null`)
* `foodCategory` being the data source (`FoundationFoods` or `SRLegacyFoods` currently)
* `foodDescription` being the full food description
* `amount` is the amount in grams
