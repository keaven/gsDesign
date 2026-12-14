## Test - name - O'Brien-Fleming

```r
res <- gsDesign(k = 4, test.type = 2, sfu = "OF")$upper
sfprint(res)
```
```
O'Brien-Fleming boundary
```

## Test - name - 'Pocock'

```r
res <- gsDesign(k = 4, test.type = 2, sfu = "Pocock")$upper
sfprint(res)
```
```
Pocock boundary
```

## Test - name - Wang-Tsiatis

```r
res <- gsDesign(test.type = 1, sfu = "WT", sfupar = .25)$upper
sfprint(res)
```
```
Wang-Tsiatis boundary with Delta = 0.25
```

## Test - Truncated

```r
param <- list(trange = c(.2, .8), sf = sfHSD, param = 1)
sf <- sfTruncated(alpha = .025, t = c(.1, .4), param)
sfprint(sf)
```
```
Hwang-Shih-DeCani spending function compressed to 0.2, 0.8 with gamma = 1
```

## Test - Trimmed

```r
param <- list(trange = c(.2, .8), sf = sfHSD, param = 1)
sf <- sfTrimmed(alpha = .025, t = c(.1, .4), param)
sfprint(sf)
```
```
Hwang-Shih-DeCani spending function trimmed at 0.2, 0.8 with gamma = 1
```
