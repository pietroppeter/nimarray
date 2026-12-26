## What was seen of Ceres in 1801 and 1802, as it was printed then.
##
## The table is that of the *Monatliche Correspondenz* of September 1801, page 280, which Zach printed and Gauss worked
## from. It was read from the scan of the Internet Archive (bub_gb_MZwAAAAAMAAJ), whose machine reading has many wrong digits. Each number was
## settled by the others: Piazzi's time of transit is the right ascension divided by 15, the longitude and latitude printed beside follow
## from the two angles, the sun's place from a modern formula, and Piazzi's own table (November, page 565) has most of them again.
## Two misprints that Olbers and Gauss had found are mended: the sun of 13 and of 19 January, one minute each.
## Five nights have no declination (11, 17, 18 and 24 January, 7 February) and are left out.
import nimarray

const
  days* = 19
  nights* = [1, 2, 3, 4, 10, 13, 14, 19, 21, 22, 23, 28, 30, 31, 32, 33, 36, 39, 42]   ## 1 is 1 January, 32 is 1 February

proc printed*(): Array {.raises: ArrayError.} =
  ## A row for each night: the hour in Palermo (counted from noon), the right ascension, the declination and the longitude of the
  ## sun, each as three numbers (whole, minutes, seconds), and the logarithm of the sun's distance.
  asarray([
    [8.0, 43.0, 17.8,  51.0, 47.0, 48.8,  15.0, 37.0, 43.5,  281.0, 1.0, 30.9,  -0.0073844],
    [8.0, 39.0, 4.6,  51.0, 43.0, 27.8,  15.0, 41.0, 5.5,  282.0, 2.0, 28.6,  -0.0073683],
    [8.0, 34.0, 53.3,  51.0, 39.0, 36.0,  15.0, 44.0, 31.6,  283.0, 3.0, 26.6,  -0.0073676],
    [8.0, 30.0, 42.1,  51.0, 35.0, 47.3,  15.0, 47.0, 57.6,  284.0, 4.0, 24.9,  -0.0073582],
    [8.0, 6.0, 15.8,  51.0, 23.0, 1.5,  16.0, 10.0, 32.0,  290.0, 10.0, 17.5,  -0.0072359],
    [7.0, 54.0, 26.2,  51.0, 22.0, 34.5,  16.0, 22.0, 49.5,  293.0, 13.0, 13.8,  -0.0071510],
    [7.0, 50.0, 31.7,  51.0, 22.0, 55.8,  16.0, 27.0, 5.7,  294.0, 14.0, 13.5,  -0.0071191],
    [7.0, 31.0, 28.5,  51.0, 32.0, 2.3,  16.0, 49.0, 16.1,  299.0, 18.0, 53.8,  -0.0069393],
    [7.0, 24.0, 2.7,  51.0, 38.0, 34.0,  16.0, 58.0, 35.9,  301.0, 20.0, 40.3,  -0.0068566],
    [7.0, 20.0, 21.7,  51.0, 42.0, 21.3,  17.0, 3.0, 18.5,  302.0, 21.0, 32.0,  -0.0068114],
    [7.0, 16.0, 43.5,  51.0, 46.0, 43.5,  17.0, 8.0, 5.5,  303.0, 22.0, 22.7,  -0.0067652],
    [6.0, 58.0, 51.3,  52.0, 13.0, 38.3,  17.0, 32.0, 54.1,  308.0, 26.0, 20.1,  -0.0064938],
    [6.0, 51.0, 52.9,  52.0, 27.0, 2.1,  17.0, 43.0, 11.0,  310.0, 27.0, 46.2,  -0.0063668],
    [6.0, 48.0, 26.4,  52.0, 34.0, 18.8,  17.0, 48.0, 21.5,  311.0, 28.0, 28.5,  -0.0062993],
    [6.0, 44.0, 59.9,  52.0, 41.0, 48.0,  17.0, 53.0, 36.3,  312.0, 29.0, 9.6,  -0.0062297],
    [6.0, 41.0, 35.8,  52.0, 49.0, 45.9,  17.0, 58.0, 57.5,  313.0, 29.0, 49.9,  -0.0061577],
    [6.0, 31.0, 31.5,  53.0, 15.0, 40.5,  18.0, 15.0, 1.0,  316.0, 31.0, 45.5,  -0.0059249],
    [6.0, 21.0, 39.2,  53.0, 44.0, 37.5,  18.0, 31.0, 23.2,  319.0, 33.0, 33.3,  -0.0056724],
    [6.0, 11.0, 58.2,  54.0, 16.0, 38.1,  18.0, 47.0, 58.8,  322.0, 34.0, 33.4,  -0.0054177]
  ])

func whole(d, m, s: float): float = d + m / 60.0 + s / 3600.0

let
  ## When Zach saw it again, on the Seeberg near Gotha: 7 December 1801, 18 hours 48 minutes 10.3 seconds after noon, in days
  ## of Palermo's clock, which is 2.63 degrees of longitude ahead.
  foundAt* = 341.0 + whole(18.0, 48.0, 10.3) / 24.0 + 2.63 / 360.0
  foundRight* = whole(178.0, 33.0, 30.65)      ## the right ascension he measured
  foundUp* = whole(11.0, 41.5, 0.0)            ## the declination, which he only estimated
