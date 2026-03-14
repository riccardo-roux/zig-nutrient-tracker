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
* clearly treat heme iron differently from non-heme iron
* clearly treat K1 differently from K2

## Usage
### Display list of foods
Pass the root directory : it contains a directory per food category (non-folder files are ignored), which all contain a food per file

### Display the full analysis of the foods specified in the given file
Pass the root directory as 1st argument
Pass the foods file as 2nd argument

Here is the foods file format :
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

### JSON script
Location : `src/json_to_dirs.zig`

#### Usage
`zig run src/json_to_dirs.zig -- JSON_file`

with `JSON_file` containing a single food category

this script creates a folder named the same as the food category in the current directory (if it doesn't exist), and stores all the foods each in a separate file
