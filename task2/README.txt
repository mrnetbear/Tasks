Команды для проверки:

0. Запуск развертывания
    chmod +x setup.sh teardown.sh
    sudo ./setup.sh

1. Связность
    sudo ip netns exec host1 ping -c 5 10.0.20.10
    sudo ip netns exec host2 ping -c 5 10.0.10.10
    sudo ip -n leaf1 route
    sudo ip -n leaf2 route

2. eBGP
    sudo vtysh -N leaf1 -c 'show bgp summary'
    sudo vtysh -N leaf2 -c 'show bgp summary'
    sudo vtysh -N leaf1 -c 'show ip route bgp'
    sudo vtysh -N leaf2 -c 'show ip route bgp'

3. bond0
    sudo ip netns exec host1 cat /proc/net/bonding/bond0
    sudo ip netns exec leaf1 cat /proc/net/bonding/bond0

4. VLAN
    sudo ip netns exec leaf1 bridge vlan show
    sudo ip netns exec leaf2 bridge vlan show
    sudo ip -n host1 -d link show bond0
    sudo ip -n leaf1 -d link show br0

5. Отключение
    sudo ./teardown.sh
    sudo ip netns list