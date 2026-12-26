## Where the loop of plain.nim spends its time in JavaScript. Six pictures of 240 by 320; Node writes down what it was doing:
##   nim js -d:nodejs -d:danger --path:src -o:profile.js profile.nim && node --cpu-prof profile.js
## profile.txt has the shares, added up by function from the file Node wrote.
import tracer, plain
for picture in 1 .. 6: discard plainPicture(camera(), scene(), 240, 320)
