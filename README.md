# eud - Electric Usage Daemon

Code that, in conjunction with 'electic-usage-downloader'
(see below), will send an email
every day with the previous day's usage total
for a meter monitored by SmartHub (again, see below).

Not a daemon, strictly, but to be run as a cron job. But I wanted that acronym. :-)



## Conops
This utilizes Ted Pearson's excellent utility, "electic-usage-downloader"; see https://github.com/tedpearson/electric-usage-downloader.


We run that code, then parse the output CSV file to total up the day's power usage,
and send an email with that info. Easy-peasy!

One hiccup: the data isn't available until sometime the following day. 
So the cron job starts looking at noon and keeps looking till 11PM. 
It *could* keep looking after that but the logic gets harder and that
doesn't seem to be needed - so far the data's always become available shortly after noon.


## Requirements
 * Linux box
 * electic-usage-downloader
 * Python3
 * Ability to install cron jobs.

## Installation
### Create electic-usage-downloader binary
The directions for this on Pearson's GitHub page were a little sparse for me,
so I will detail it a bit. This may be obvious to those more versed in Go than I am.

`electic-usage-downloader` is a Go program, and as such you compile the source code
and create a binary to execute. My main homelab server is a Raspberry Pi,
but I created the binary for it on my desktop, an AMD machine, very easily.

So you need to install Go somewhere. You may want the latest-and-greatest, 
or you may do as I did and just use your distro's package. `sudo apt install golang-go`

On your Go machine,
`
GOOS=linux GOARCH=arm64 go build -o electric-usage-downloader-rpi
`.
This results in the binary executable `electric-usage-downloader-rpi` that you need to copy to your server. That's the name expected by this code, but YMMV.

### Set up .local/bin
I put the code in the following locations; YMMV. (Other files elided)

```
rob@pi4:~/.local/bin $ tree
├── checkShireUsage2.sh
├── eud
│   ├── config.yaml
│   ├── electric-usage-downloader-rpi
│   └── read_days_total.py
```
  

## Configuration
### Configure electic-usage-downloader
You will need to edit `config.yaml` with your SmarHub account info. See https://github.com/tedpearson/electric-usage-downloader - those instructions worked for me, first time! 

### Configure this code

### Install cron job
Depending on what-all you have going on your server, you might want to 
schedule this for an off-time, although I don't think it's very
processor-intensive.

My system does nothing at 33 minutes past the hour, so
```
 # check power usage at the SeaShire from noon to 11PM
33 12-23 * * * /home/rob/.local/bin/checkShireUsage2.sh >> /home/rob/.local/state/eud/eud.log 2>&1
```


## Checking status
### Log file
`tail ~/.local/state/eud/eud.log`

If you see this in the log
```
Data received, transforming...
panic: runtime error: index out of range [1] with length 1
...
```
followed by many lines of Go traceback, it's OK - that's what it looks like when the data isn't ready yet.


### System log
`journalctl -t eud`

## Bugs, issues, To-Do
* When to poll for data?
The data for a given day isn't immediately available. It remains to be seen
just when the best time to poll for the freshest data is. There is probably (?)
no harm in starting too early in the day, but I've never seen it be ready 
before noon.

* Are we sure partial day failure gets trapped?


