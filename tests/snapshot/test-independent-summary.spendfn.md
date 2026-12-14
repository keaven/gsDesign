## Test: upper bound is - O'Brien-Fleming

```r
res <- gsDesign(k = 5, test.type = 2, n.fix = 800, sfu = "OF")
summary.spendfn(res$upper)
```
```
[1] "O'Brien-Fleming boundary"
```

## Test: upper bound is - Pocock

```r
res <- gsDesign(k = 5, test.type = 2, n.fix = 800, sfu = "Pocock")
summary.spendfn(res$upper)
```
```
[1] "Pocock boundary"
```

## Test: upper bound is - WT

```r
res <- gsDesign(k = 5, test.type = 2, sfupar = .25, sfu = "WT")
summary.spendfn(res$upper)
```
```
[1] "Wang-Tsiatis boundary with Delta = 0.25"
```

## Test: Truncated object

```r
param <- list(trange = c(.2, .8), sf = sfHSD, param = 1)
sf <- sfTruncated(alpha = .025, t = c(.1, .4), param)
summary.spendfn(sf)
```
```
[1] "Hwang-Shih-DeCani spending function compressed to 0.2, 0.8  with gamma = 1"
```

## Test: Trimmed object

```r
param <- list(trange = c(.2, .8), sf = sfHSD, param = 1)
sf <- sfTrimmed(alpha = .025, t = c(.1, .4), param)
summary.spendfn(sf)
```
```
[1] "Hwang-Shih-DeCani spending function trimmed at 0.2, 0.8  with gamma = 1"
```

## Test: for Gapped object

```r
param <- list(trange = c(.2, .8), sf = sfHSD, param = 1)
sf <- sfGapped(alpha = .025, t = c(.1, .4), param)
summary.spendfn(sf)
```
```
[1] "Hwang-Shih-DeCani spending function no spending in 0.2, 0.8  with gamma = 1"
```
