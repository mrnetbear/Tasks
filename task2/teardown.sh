#!/bin/sh

/usr/lib/frr/frrinit.sh stop leaf1
/usr/lib/frr/frrinit.sh stop leaf2
ip netns del host1
ip netns del leaf1
ip netns del leaf2
ip netns del host2
rm -rf /etc/frr/leaf1 /etc/frr/leaf2