# Amortable

Amortable is a loan payment calculator and amortization schedule printer written in Ruby.

## Instructions

```
1. Download and unzip
2. Open terminal and go to unzip directory
3. Run script with ruby command 'ruby amortable.rb'
```

## Running in console

```
  LOAN PARAMETERS
  ────────────────────────────────────────────────────────────

  Annual interest rate % (e.g. 25): 25
  Principal amount: 5000
  Number of periods: 12

  Payment type:
    1) Monthly
    2) Biweekly
    3) Weekly
  Select (1/2/3): 1

┌──────────────────────────────────────────────────────────────┐
│                AMORTABLE  —  Loan Calculator                 │
└──────────────────────────────────────────────────────────────┘

  LOAN INFORMATION
  ────────────────────────────────────────────────────────────
  Principal:                        $5000.00
  Annual interest rate:             25.0000%
  Payment type:                     Monthly
  Number of periods:                12 monthly payments
  ────────────────────────────────────────────────────────────
  Payment per period:               $475.22
  Total to pay:                     $5702.64
  Total interest:                   $702.64

  AMORTIZATION SCHEDULE

  ┌────────┬────────────┬────────────┬────────────┬──────────────┐
  │ Period │    Payment │  Principal │   Interest │      Balance │
  ├────────┼────────────┼────────────┼────────────┼──────────────┤
  │      1 │    $475.22 │    $371.05 │    $104.17 │     $4628.95 │
  │      2 │    $475.22 │    $378.78 │     $96.44 │     $4250.17 │
  │      3 │    $475.22 │    $386.67 │     $88.55 │     $3863.50 │
  │      4 │    $475.22 │    $394.73 │     $80.49 │     $3468.77 │
  │      5 │    $475.22 │    $402.95 │     $72.27 │     $3065.82 │
  │      6 │    $475.22 │    $411.35 │     $63.87 │     $2654.47 │
  │      7 │    $475.22 │    $419.92 │     $55.30 │     $2234.55 │
  │      8 │    $475.22 │    $428.67 │     $46.55 │     $1805.88 │
  │      9 │    $475.22 │    $437.60 │     $37.62 │     $1368.28 │
  │     10 │    $475.22 │    $446.71 │     $28.51 │      $921.57 │
  │     11 │    $475.22 │    $456.02 │     $19.20 │      $465.55 │
  │     12 │    $475.22 │    $465.52 │      $9.70 │        $0.00 │
  └────────┴────────────┴────────────┴────────────┴──────────────┘
```

## Screenshots

![Amortable](screenshots/amortable.png)

## Authors

* **Jesús Francisco Rodríguez Pérez** - *Initial work* - [tolesco](https://github.com/tolesco)

See also the list of [contributors](https://github.com/tolesco/ruby-amortization-calculator/contributors) who participated in this project.

## License

This project is licensed under the MIT License - see the [LICENSE.md](LICENSE) file for details
