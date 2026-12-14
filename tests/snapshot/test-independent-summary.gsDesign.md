## Test - gsSurv

```r
xgs <- gsSurv(lambdaC = .2, hr = .4, eta = .2, T = 2, minfup = 1.5)
summary.gsDesign(xgs)
```
```
[1] "Asymmetric two-sided group sequential design with non-binding futility bound, 3 analyses, time-to-event outcome with sample size 314 and 57 events required, 90 percent power, 2.5 percent (1-sided) Type I error (sample size/power method: Lachin-Foulkes) to detect a hazard ratio of 0.4. Enrollment and total study durations are assumed to be 0.5 and 2 months, respectively. Efficacy bounds derived using a Hwang-Shih-DeCani spending function with gamma = -4. Futility bounds derived using a Hwang-Shih-DeCani spending function with gamma = -2."
```

## Test - gsSurv change in snapshot

```r
xgs <- gsSurv(lambdaC = .2, hr = .56, eta = .1, T = 2, minfup = 1.5)
summary.gsDesign(xgs)
```
```
[1] "Asymmetric two-sided group sequential design with non-binding futility bound, 3 analyses, time-to-event outcome with sample size 628 and 137 events required, 90 percent power, 2.5 percent (1-sided) Type I error (sample size/power method: Lachin-Foulkes) to detect a hazard ratio of 0.56. Enrollment and total study durations are assumed to be 0.5 and 2 months, respectively. Efficacy bounds derived using a Hwang-Shih-DeCani spending function with gamma = -4. Futility bounds derived using a Hwang-Shih-DeCani spending function with gamma = -2."
```

## Test - gsSurv - test.type = 1

```r
xgs <- gsSurv(lambdaC = .2, test.type = 1, hr = .4, eta = .2, T = 2, minfup = 1.5)
summary.gsDesign(xgs)
```
```
[1] "One-sided group sequential design with 3 analyses, time-to-event outcome with sample size 298 and 54 events required, 90 percent power, 2.5 percent (1-sided) Type I error (sample size/power method: Lachin-Foulkes) to detect a hazard ratio of 0.4. Enrollment and total study durations are assumed to be 0.5 and 2 months, respectively. Efficacy bounds derived using a Hwang-Shih-DeCani spending function with gamma = -4."
```

## Test - gsSurv - test.type = 2

```r
xgs <- gsSurv(lambdaC = .2, test.type = 2, hr = .4, eta = .2, T = 2, minfup = 1.5)
summary.gsDesign(xgs)
```
```
[1] "Symmetric two-sided group sequential design with 3 analyses, time-to-event outcome with sample size 298 and 54 events required, 90 percent power, 2.5 percent (1-sided) Type I error (sample size/power method: Lachin-Foulkes) to detect a hazard ratio of 0.4. Enrollment and total study durations are assumed to be 0.5 and 2 months, respectively. Bounds derived using a  Hwang-Shih-DeCani spending function with gamma = -4."
```

## Test - gsSurv - test.type = 3

```r
xgs <- gsSurv(lambdaC = .2, test.type = 3, hr = .4, eta = .2, T = 2, minfup = 1.5)
summary.gsDesign(xgs)
```
```
[1] "Asymmetric two-sided group sequential design with binding futility bound, 3 analyses, time-to-event outcome with sample size 308 and 56 events required, 90 percent power, 2.5 percent (1-sided) Type I error (sample size/power method: Lachin-Foulkes) to detect a hazard ratio of 0.4. Enrollment and total study durations are assumed to be 0.5 and 2 months, respectively. Efficacy bounds derived using a Hwang-Shih-DeCani spending function with gamma = -4. Futility bounds derived using a Hwang-Shih-DeCani spending function with gamma = -2."
```

## Test for gsSurv - hr0 < 1

```r
xgs <- gsSurv(lambdaC = .2, hr0 = .4, eta = .2, T = 2, minfup = 1.5)
summary.gsDesign(xgs)
```
```
[1] "Asymmetric two-sided group sequential design with non-binding futility bound, 3 analyses, time-to-event outcome with sample size 1506 and 311 events required, 90 percent power, 2.5 percent (1-sided) Type I error (sample size/power method: Lachin-Foulkes) to detect a hazard ratio of 0.6 with a null hypothesis hazard ratio of 0.4. Enrollment and total study durations are assumed to be 0.5 and 2 months, respectively. Efficacy bounds derived using a Hwang-Shih-DeCani spending function with gamma = -4. Futility bounds derived using a Hwang-Shih-DeCani spending function with gamma = -2."
```

## Test:  nSurvival object

```r
ss <- nSurvival(
  lambda1 = .2, lambda2 = .1, eta = .1, Ts = 2, Tr = .5,
  sided = 1, alpha = .025, ratio = 2
)
xs <- gsDesign(
  nFixSurv = ss$n, n.fix = ss$nEvents,
  delta1 = log(ss$lambda2 / ss$lambda1)
)
summary.gsDesign(xs)
```
```
[1] "Asymmetric two-sided group sequential design with non-binding futility bound, 3 analyses, time-to-event outcome with sample size 530 and 100 events required, 90 percent power, 2.5 percent (1-sided) Type I error. Efficacy bounds derived using a Hwang-Shih-DeCani spending function with gamma = -4. Futility bounds derived using a Hwang-Shih-DeCani spending function with gamma = -2."
```

## Test gsDesign summary for nSurvival

```r
ss <- nSurvival(
  lambda1 = .2, lambda2 = .1, eta = .1, Ts = 2, Tr = .5,
  sided = 1, alpha = 0.05, ratio = 2
)
xs <- gsDesign(
  nFixSurv = ss$n, n.fix = ss$nEvents,
  delta1 = log(ss$lambda2 / ss$lambda1)
)
summary.gsDesign(xs)
```
```
[1] "Asymmetric two-sided group sequential design with non-binding futility bound, 3 analyses, time-to-event outcome with sample size 430 and 82 events required, 90 percent power, 2.5 percent (1-sided) Type I error. Efficacy bounds derived using a Hwang-Shih-DeCani spending function with gamma = -4. Futility bounds derived using a Hwang-Shih-DeCani spending function with gamma = -2."
```

## Test:  nBinomial object

```r
np <- nBinomial(p1 = .15, p2 = .10)
xp <- gsDesign(n.fix = np, endpoint = "Binomial", delta1 = .05)
summary.gsDesign(xp)
```
```
[1] "Asymmetric two-sided group sequential design with non-binding futility bound, 3 analyses, sample size 1963, 90 percent power, 2.5 percent (1-sided) Type I error. Efficacy bounds derived using a Hwang-Shih-DeCani spending function with gamma = -4. Futility bounds derived using a Hwang-Shih-DeCani spending function with gamma = -2."
```

## Test gsDesign summary -test.type = 2

```r
xgs <- gsDesign(k = 4, test.type = 2, sfu = "Pocock")
summary.gsDesign(xgs)
```
```
[1] "Symmetric two-sided group sequential design with 4 analyses, sample size 2, 90 percent power, 2.5 percent (1-sided) Type I error. Bounds derived using a  Pocock boundary."
```
