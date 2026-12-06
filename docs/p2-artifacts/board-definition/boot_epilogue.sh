#!/bin/sh

# This is a temp solution for JI#424983
# Need to update when the "hub is done starting" notification is available in the future
echo "msg::start_all_delegates" >> "/pps/services/launcher/control"
