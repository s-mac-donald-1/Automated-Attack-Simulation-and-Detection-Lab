## How It Works
- This module aims to configure an ephemeral Wazuh environment, across 3 docker nodes - configured as compose services.
- To persist storage for the cluster between deletions, go to the docker-compose.yml, and uncomment lines 31-41, 64, 93-94, 101-115
- If you want to add configurations as files at deploy time, make sure to have volume persistence is diabled -- then map the node volume to a local directory as follows: "- host_path:container_path"
- For accessing the cluster, use  https://localhost:443 on your host machine. Likewise, all other access to the cluster is published by exposed port on the host machine. See "ports:" under each service in docker-compose.yml, and Wazuh documentation for more info.
