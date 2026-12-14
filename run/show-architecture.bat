@echo off
echo === Running containers ===
docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"
echo.
echo === Volumes ===
docker volume ls --filter name=fa23-bse-063
echo.
echo === Network ===
docker network ls --filter name=fa23-bse-063
echo.
echo === CPU and memory limits ===
docker inspect -f "{{.Name}}  NanoCPUs={{.HostConfig.NanoCpus}}  Memory={{.HostConfig.Memory}}" fa23-bse-063-jenkins-controller fa23-bse-063-jenkins-agent
pause
