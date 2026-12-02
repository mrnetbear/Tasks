#!/bin/sh

#--------------namespaces--------------
ip netns add host1
ip netns add leaf1
ip netns add host2
ip netns add leaf2
#--------------------------------------

#--------------creating-connections--------------
ip link add eth1 netns host1 type veth peer name swp1 netns leaf1 #two connections for host1 <--> leaf1
ip link add eth2 netns host1 type veth peer name swp2 netns leaf1
#------------------------------------------------
ip link add uplink netns leaf1 type veth peer name uplink netns leaf2 #one connection for leaf1 <--> leaf2
#------------------------------------------------
ip link add eth1 netns host2 type veth peer name swp1 netns leaf2 #one connection for host2 <--> leaf2
#------------------------------------------------

#--------------adding-bond-for-host1<-->leaf1--------------
ip netns exec host1 ip link add bond0 type bond mode active-backup miimon 100 #adding bond0 to host0
ip netns exec host1 ip link set eth1 master bond0 #connecting veths
ip netns exec host1 ip link set eth2 master bond0
#----------------------------------------------------------
ip netns exec leaf1 ip link add bond0 type bond mode active-backup miimon 100 #adding bond0 to leaf1
ip netns exec leaf1 ip link set swp1 master bond0 #connecting veths
ip netns exec leaf1 ip link set swp2 master bond0
#----------------------------------------------------------

#--------------setting-VLAN--------------
ip netns exec host1 ip link add link bond0 name bond0.10 type vlan id 10 #VLAN 10 up to bond0 at rack 1
ip netns exec host1 ip addr add 10.0.10.10/24 dev bond0.10  #setting address for device bond0.10
#----------------------------------------
ip netns exec host2 ip link add link eth1 name eth1.20 type vlan id 20 #VLAN 20 up to eth1 at rack 2
ip netns exec host2 ip addr add 10.0.20.10/24 dev eth1.20 #setting address for device eth1.20
#----------------------------------------

#--------------setting-bridge-on-leaf1--------------
ip netns exec leaf1 ip link add br0 type bridge vlan_filtering 1 #creating bridge br0 with vlan_filtering on leaf1
ip netns exec leaf1 ip link set bond0 master br0 #connecting bond0 with bridge br0
ip netns exec leaf1 bridge vlan add dev bond0 vid 10 #setting filter entries
ip netns exec leaf1 bridge vlan add dev br0 vid 10 self
ip netns exec leaf1 ip link add link br0 name br0.10 type vlan id 10 #vlan on bridge
ip netns exec leaf1 ip addr add 10.0.10.1/24 dev br0.10 #setting address for bridge
#---------------------------------------------------

#--------------setting-bridge-on-leaf2--------------
ip netns exec leaf2 ip link add br0 type bridge vlan_filtering 1 #creating bridge br0 with vlan_filtering on leaf2
ip netns exec leaf2 ip link set swp1 master br0 #connecting swp1 with bridge br0
ip netns exec leaf2 bridge vlan add dev swp1 vid 20 #setting filter entries
ip netns exec leaf2 bridge vlan add dev br0 vid 20 self
ip netns exec leaf2 ip link add link br0 name br0.20 type vlan id 20 #vlan on bridge
ip netns exec leaf2 ip addr add 10.0.20.1/24 dev br0.20 #setting address for bridge
#---------------------------------------------------

#--------------setting-adresses-for-leafs--------------
ip netns exec leaf1 ip addr add 172.16.0.0/31 dev uplink #setting address for leaf1 at device uplink
ip netns exec leaf2 ip addr add 172.16.0.1/31 dev uplink #setting address for leaf2 at device uplink
#-----------------------------------------------------

#--------------launching_interfaces--------------
for ns in host1 leaf1 leaf2 host2; do
    for dev in $(ip netns exec $ns ls /sys/class/net); do
        ip netns exec $ns ip link set $dev up
    done
done
#------------------------------------------------

#-------------setting-gateway-on-hosts-------------
ip netns exec host1 ip route add default via 10.0.10.1
ip netns exec host2 ip route add default via 10.0.20.1
#--------------------------------------------------

#-------------setting-routing-on-leafs-------------
ip netns exec leaf1 sysctl -w net.ipv4.ip_forward=1
ip netns exec leaf2 sysctl -w net.ipv4.ip_forward=1
#--------------------------------------------------

#-------------setting-FRR-------------
for ns in leaf1 leaf2; do
    mkdir -p /etc/frr/$ns
    cp frr/$ns/frr.conf /etc/frr/$ns/frr.conf
    cp frr/daemons /etc/frr/$ns/daemons
    echo "service integrated-vtysh-config" > /etc/frr/$ns/vtysh.conf
    chown -R frr:frr /etc/frr/$ns
    /usr/lib/frr/frrinit.sh start $ns
done
#-------------------------------------

echo "Ready! Check ip netns exec host1 ping 10.0.20.10"
