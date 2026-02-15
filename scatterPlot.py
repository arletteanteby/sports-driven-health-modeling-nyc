#!/usr/bin/env python3
import matplotlib.pyplot as plt
import math

f = plt.figure()

dates=[]
views = []
ems_ratios = []
epi_ratios = []
events = []

for line in open("sports_ems_epi_compound_daily.txt"):
    line = line.strip()
    date, ems_ratio, epi_ratio, viewership, event = line.split("|")

    dates.append(date)
    views.append(math.log(float(viewership)))
    ems_ratios.append(math.log(float(ems_ratio)))
    epi_ratios.append(math.log(float(epi_ratio)))
    events.append(event)
    
plt.scatter(views, ems_ratios, alpha=0.5, label="EMS ratio")
plt.scatter(views, epi_ratios, alpha=0.5, label="EPI ratio")

sorted_epi = sorted(range(len(epi_ratios)),key=lambda x: epi_ratios[x])
lowest_epi = sorted_epi[:10]

print("Lowest EPI ratio days: ")
for i in lowest_epi:
     print(events[i], dates[i])
     
plt.xlabel("Viewership: Millions")
plt.ylabel("Ratio")

plt.title("EMS and EPI Ratios vs Sports Viewership")
plt.legend()

f.savefig("scatterPlot.pdf")
plt.show()
