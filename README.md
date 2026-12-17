# Multi-Container Deployment with Maven, Docker & Docker Compose

[![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![Docker Compose](https://img.shields.io/badge/Docker%20Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://docs.docker.com/compose/)
[![Apache Tomcat](https://img.shields.io/badge/Apache%20Tomcat-F8DC75?style=for-the-badge&logo=apache-tomcat&logoColor=black)](https://tomcat.apache.org/)
[![Nginx](https://img.shields.io/badge/Nginx-009639?style=for-the-badge&logo=nginx&logoColor=white)](https://nginx.org/)
[![Apache Maven](https://img.shields.io/badge/Apache%20Maven-C71A36?style=for-the-badge&logo=apache-maven&logoColor=white)](https://maven.apache.org/)
[![AWS EC2](https://img.shields.io/badge/AWS%20EC2-FF9900?style=for-the-badge&logo=amazon-aws&logoColor=white)](https://aws.amazon.com/ec2/)

A DevOps project demonstrating multi-container orchestration, Java application packaging, and web server configuration deployed via Docker Compose on an AWS EC2 Linux instance.

---

## 📑 Table of Contents
- [Project Overview](#-project-overview)
- [Architecture & Network Topology](#-architecture--network-topology)
- [Deployed Applications & Live Screenshots](#-deployed-applications--live-screenshots)
- [Technologies Used](#-technologies-used)
- [Repository Structure](#-repository-structure)
- [Container Implementation Details](#-container-implementation-details)
- [Getting Started & Local Deployment](#-getting-started--local-deployment)
- [DevOps Competencies Demonstrated](#-devops-competencies-demonstrated)
- [Troubleshooting & Verification](#-troubleshooting--verification)
- [Future Enhancements](#-future-enhancements)

---

## 📌 Project Overview

This project showcases an end-to-end containerized deployment consisting of two independent services orchestrated through Docker Compose:

1. **Java Web Application (`facebook.war`):** An autonomous web service packaged into a Web Application Archive (WAR) using Apache Maven and deployed on an Apache Tomcat application server (exposed on host port `8080`).
2. **Static Frontend Dashboard (`WeatherSphere`):** A responsive, client-side dashboard hosted using a high-performance Nginx web server (exposed on host port `8086`).

Both services run in isolated Docker containers, leveraging bridged networking and port mapping on an AWS EC2 virtual machine.

---

## 🏗 Architecture & Network Topology

```text
                           +----------------------------------------+
                           |           Internet / Clients           |
                           +----------------------------------------+
                                        |              |
                               [Port 8080]            [Port 8086]
                                        v              v
+----------------------------------------------------------------------------------+
| AWS EC2 Linux Host (Security Group: Allow 8080, 8086, 22)                       |
|                                                                                  |
|   +--------------------------------------------------------------------------+   |
|   | Docker Engine / Docker Compose (Default Bridge Network)                 |   |
|   |                                                                          |   |
|   |   +--------------------------+          +----------------------------+   |   |
|   |   | Tomcat Container         |          | Nginx Container            |   |   |
|   |   | Image: tomcat:10-jdk17   |          | Image: nginx:alpine        |   |   |
|   |   |                          |          |                            |   |   |
|   |   | /usr/local/tomcat/       |          | /usr/share/nginx/html/     |   |   |
|   |   |  └── webapps/facebook/   |          |  └── index.html            |   |   |
|   |   |                          |          |                            |   |   |
|   |   | Listening: :8080         |          | Listening: :80             |   |   |
|   |   +--------------------------+          +----------------------------+   |   |
|   +--------------------------------------------------------------------------+   |
+----------------------------------------------------------------------------------+
```

---

## 📸 Deployed Applications & Live Screenshots

Both applications are active and verified on an AWS EC2 instance:

### 1. Java Tomcat Web Service (`/facebook/`)
- **Container Host Port:** `8080`
- **Application Path:** `http://<EC2_PUBLIC_IP>:8080/facebook/`
- **Description:** Java web service running inside Apache Tomcat container, processing requests via servlet context.

![Agentic Weather Prediction Agent on Tomcat](screenshots/2026-12-16_145740.png)

---

### 2. WeatherSphere Dashboard (`Nginx`)
- **Container Host Port:** `8086`
- **Application Path:** `http://<EC2_PUBLIC_IP>:8086/`
- **Description:** Static frontend web application served directly from Nginx document root (`/usr/share/nginx/html`).

![WeatherSphere Global Weather Dashboard on Nginx](screenshots/2026-12-16_145754.png)

---

## 🛠 Technologies Used

| Category | Tool / Technology | Purpose |
| :--- | :--- | :--- |
| **Cloud Hosting** | AWS EC2 (Ubuntu Linux) | Cloud compute environment running Docker Engine |
| **Containerization** | Docker Engine | Application runtime and container lifecycle management |
| **Orchestration** | Docker Compose | Multi-container declarative orchestration and networking |
| **App Server** | Apache Tomcat | Servlet container hosting the packaged Java WAR file |
| **Web Server** | Nginx | Reverse proxy / high-performance static file delivery |
| **Build Automation** | Apache Maven | Compilation, dependency resolution, and packaging of `.war` file |
| **Language** | Java, HTML5, CSS3, JavaScript | Source code for both backend service and frontend dashboard |
| **Version Control**| Git & GitHub | Source code tracking and configuration management |

---

## 📂 Repository Structure

```text
Maven-war-X-Docker-Compose/
├── docker-compose.yml          # Multi-container service definitions
├── HTML/
│   ├── Dockerfile              # Nginx image definition
│   └── index.html              # Static frontend application
├── Maven/
│   ├── Dockerfile              # Tomcat deployment image definition
│   └── facebook/               # Java application root directory
│       ├── pom.xml             # Maven build configuration
│       ├── src/                # Java source and webapp assets
│       └── target/
│           └── facebook.war    # Compiled artifact deployed to Tomcat
└── screenshots/                # Verification screenshots
    ├── 2026-12-16_145740.png
    └── 2026-12-16_145754.png
```

---

## ⚙️ Container Implementation Details

### `docker-compose.yml`
```yaml
version: '3.8'

services:
  maven-app:
    build:
      context: ./Maven
      dockerfile: Dockerfile
    container_name: tomcat_app
    ports:
      - "8080:8080"
    restart: always
    networks:
      - app-network

  html-app:
    build:
      context: ./HTML
      dockerfile: Dockerfile
    container_name: nginx_website
    ports:
      - "8086:80"
    restart: always
    networks:
      - app-network

networks:
  app-network:
    driver: bridge
```

### Multi-Stage Build Recommendation (`Maven/Dockerfile`)
To eliminate manual local compilation requirements and build artifacts inside an isolated container pipeline:

```dockerfile
# Stage 1: Build Java WAR artifact using Maven
FROM maven:3.9-eclipse-temurin-17 AS builder
WORKDIR /build
COPY facebook/pom.xml .
COPY facebook/src ./src
RUN mvn clean package -DskipTests

# Stage 2: Deploy WAR artifact to Tomcat runtime
FROM tomcat:10.1-jdk17-temurin
LABEL maintainer="cicihebuzor@gmail.com"
COPY --from=builder /build/target/*.war /usr/local/tomcat/webapps/facebook.war
EXPOSE 8080
CMD ["catalina.sh", "run"]
```

### Static Hosting (`HTML/Dockerfile`)
```dockerfile
FROM nginx:alpine
LABEL maintainer="cicihebuzor@gmail.com"
COPY index.html /usr/share/nginx/html/index.html
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=3s \
  CMD wget --quiet --tries=1 --spider http://localhost:80/ || exit 1
CMD ["nginx", "-g", "daemon off;"]
```

---

## 🚀 Getting Started & Local Deployment

### Prerequisites
- Docker Engine installed (`>= 24.0.0`)
- Docker Compose installed (`>= v2.20.0`)
- Git

### 1. Clone the Repository
```bash
git clone https://github.com/Ihebuzor/Maven-war-X-Docker-Compose.git
cd Maven-war-X-Docker-Compose
```

### 2. Build and Launch Containers
```bash
docker compose up -d --build
```

### 3. Verify Container Status
```bash
docker compose ps
```

Expected output:
```text
NAME            IMAGE                        COMMAND                  SERVICE      CREATED          STATUS          PORTS
nginx_website   maven-war-x-compose-html     "/docker-entrypoint.…"   html-app     10 seconds ago   Up 9 seconds    0.0.0.0:8086->80/tcp
tomcat_app      maven-war-x-compose-maven    "catalina.sh run"        maven-app    10 seconds ago   Up 9 seconds    0.0.0.0:8080->8080/tcp
```

### 4. Access the Endpoints
- **Java Tomcat Service:** `http://localhost:8080/facebook/`
- **WeatherSphere Dashboard:** `http://localhost:8086/`

---

## 💼 DevOps Competencies Demonstrated

- **Container Lifecycle Management:** Custom image layer creation, minimizing image footprint with Alpine runtimes, explicit port mappings, and process execution flags (`daemon off;`, `catalina.sh run`).
- **Multi-Service Orchestration:** Composed services sharing Docker bridge networking, configured for automatic restart and decoupled maintenance.
- **Java Application Delivery:** Packaging Java web applications into `.war` format and deploying under Tomcat's servlet container path structure (`/webapps`).
- **Web Server Hosting:** Production Nginx deployment for static asset delivery with custom health checks.
- **Cloud Infrastructure Setup:** Configured on AWS EC2, including Linux security group ingress rule management for ports `22`, `8080`, and `8086`.

---

## 🔍 Troubleshooting & Verification

| Issue | Potential Cause | Resolution |
| :--- | :--- | :--- |
| **Tomcat 404 Not Found** | Missing context path or unextracted WAR | Access the exact context root: `http://<IP>:8080/facebook/`. Verify artifact presence via `docker exec -it tomcat_app ls /usr/local/tomcat/webapps`. |
| **Connection Refused on EC2** | AWS Security Group rule missing | In AWS EC2 Console, ensure Inbound Rules allow Custom TCP ports `8080` and `8086` from `0.0.0.0/0` (or your client IP). |
| **Port Conflict on Host** | Host port `8080` or `8086` already bound | Check occupied ports using `sudo netstat -tlpn \| grep -E '8080\|8086'` and modify host ports in `docker-compose.yml`. |

To inspect container logs in real time:
```bash
docker compose logs -f
```

---

## 📈 Future Enhancements

- [ ] **Jenkins Declarative Pipeline:** Automate `git pull` -> `mvn clean package` -> `docker build` -> `docker compose up`.
- [ ] **Docker Hub Integration:** Tag and push versioned images (`v1.0.0`) to Docker Hub registry.
- [ ] **Reverse Proxy Layer:** Configure a front-facing Nginx container to route subdomains (`api.example.com` -> Tomcat, `app.example.com` -> Dashboard) over SSL/TLS (Let's Encrypt).
- [ ] **Observability:** Integrate Prometheus and Grafana for container metrics and resource utilization tracking.
