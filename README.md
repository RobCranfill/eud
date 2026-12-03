# eud
Electric Usage Daemon

Code that, in conjunction with 'electic-usage-downloader'
(see below), will send an email
every day with the previous day's usage total
for a meter monitored by SmartHub (again, see below).

Not a daemon, strictly, but to be run as a cron job. But I wanted that acronym. :-)



# Conops
This utilizes Ted Pearson's excellent utility, "electic-usage-downloader"; see https://github.com/tedpearson/electric-usage-downloader.

We run that code, then parse the output CSV file to total up the day's power usage,
and send an email with that info. Easy-peasy!


# Requirements
 * Linux box
 * electic-usage-downloader
 * Python3
 * Ability to install cron jobs.

# Installation
## Create electic-usage-downloader binary
The directions for this on Pearson's GitHub page were a little sparse for me,
so I will detail it a bit. This may be obvious more versed in Go than I am.

electic-usage-downloader is a Go program, and as such you can (and should) 
easily create a binary to execute. My main homelab server is a Raspberry Pi,
but I created the binary on my desktop, an AMD machine, very easily.

So you need to install Go somewhere. You may want the latest-and-greatest, 
or you may do as I did and just use your distro's package. `sudo apt install golang-go`

On your Go machine, 

`
GOOS=linux GOARCH=arm64 go build -o electric-usage-downloader-rpi
`
This results in the binary executable `electric-usage-downloader-rpi` that you need to copy to your server. That's the name expected by this code, but YMMV.


# Configuration
## Configure electic-usage-downloader
See https://github.com/tedpearson/electric-usage-downloader - those instructions worked for me, first time!

## Configure this code

## Install cron job
Depending on what-all you have going on your server, you might want to 
schedule this for an off-time, although I don't think it's very
processor-intensive at all.

My system does nothing at 33 minutes past the hour, so
`
# check power usage at the SeaShire
33 6 * * * /home/rob/.local/bin/checkShireUsage.sh >> /home/rob/.local/state/eud/eud.log 2>&1
`


# Checking status
## Log file
`tail ~/.local/state/eud/eud.log`

## System log
`journalctl -t eud`

# Bugs, issues, To-Do
* When to poll for data?
The data for a given day isn't immediately available. It remains to be seen
just when the best time to poll for the freshest data is. Can we make the code retry until it gets good data?

* Are we sure partial day failure gets trapped?


