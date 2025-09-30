## Network Setup

Before starting the application, you need to create a dedicated Docker network with specific subnet configuration. This network enables communication between containers and allows for static IP assignments.

### Create the Docker Network

``bash
docker network create --driver=bridge --subnet=11.82.0.0/16 docker_network
``

This command creates a new Docker network with the following specifications:
- Network name: `docker_network`
- Driver: `bridge` (standard Docker network driver for single-host networking)
- Subnet: `11.82.0.0/16` (allows for approximately 65,534 unique IP addresses)
- IP range: from `11.82.0.1` to `11.82.255.254`

### Why This Network Configuration?

1. **Static IPs**: Enables assignment of fixed IP addresses to containers
2. **Service Discovery**: Allows containers to communicate using service names
3. **Isolation**: Provides network isolation for the application stack
4. **Traefik Integration**: Facilitates proper routing through the Traefik reverse proxy

### Verify Network Creation

To verify the network was created correctly:
```bash
docker network ls | grep docker_network
```