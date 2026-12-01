# Laboratorio Hadoop con Docker

Clúster Hadoop 3.4.1: un NameNode, dos DataNodes, un ResourceManager y un NodeManager. No incluye trabajos MapReduce ni Spark. YARN queda preparado para prácticas posteriores.

## Requisitos
Docker Desktop con contenedores Linux (Windows: backend WSL2), o Docker Engine con Compose v2 en Linux. Recomendación: 8 GB de RAM disponibles para Docker y espacio libre para imágenes y datos. Internet para descargar la imagen.

## Arranque
Descomprime el ZIP y abre una terminal en la carpeta hadoop-cluster.

```bash
docker compose pull
docker compose up -d
docker compose ps
```

Espera a que arranquen los servicios. Comprueba:

```bash
docker compose exec namenode /opt/hadoop/bin/hdfs dfsadmin -report
docker compose exec resourcemanager /opt/hadoop/bin/yarn node -list
```

Deben aparecer dos DataNodes vivos y un NodeManager RUNNING. Si aún no aparecen, espera y repite. Interfaces: http://localhost:9870 (HDFS) y http://localhost:8088 (YARN).

## Práctica HDFS
Desde la terminal del anfitrión:

```bash
docker compose exec namenode bash
```

Dentro del contenedor:

```bash
export PATH=/opt/hadoop/bin:$PATH
hdfs dfsadmin -safemode get
hdfs dfs -mkdir -p /input
hdfs dfs -put -f /data/ventas.csv /input/
hdfs dfs -ls /input
hdfs dfs -cat /input/ventas.csv
hdfs fsck /input -files -blocks -locations
exit
```

Comprueba que el archivo tiene dos réplicas antes de continuar. El CSV pequeño ocupa un solo bloque lógico; las réplicas no son bloques distintos.

## Tolerancia a fallos
Desde el anfitrión:

```bash
docker compose stop datanode1
docker compose exec namenode /opt/hadoop/bin/hdfs dfs -cat /input/ventas.csv
docker compose start datanode1
```

La lectura debe funcionar si ambas réplicas existían. La detección de caída en el NameNode puede tardar varios minutos. No hay alta disponibilidad del NameNode ni protección frente a la caída del equipo físico.

## Parada y persistencia
`docker compose down` conserva los volúmenes. `docker compose up -d` recupera el clúster. Para borrar TODOS los datos y reiniciar desde cero: `docker compose down -v` (destructivo).

## Scripts opcionales
Desde Bash (Linux o WSL): `bash scripts/start.sh`, `bash scripts/status.sh`, `bash scripts/upload.sh`, `bash scripts/stop.sh`. En PowerShell utiliza los comandos Docker anteriores directamente.

## Diagnóstico
- `docker compose logs --tail=100 namenode` y `docker compose logs --tail=100 datanode1`.
- `docker compose logs --tail=100 nodemanager` para YARN.


