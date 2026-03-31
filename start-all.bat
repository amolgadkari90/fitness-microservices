@echo off

echo ==========================================
echo Starting Kafka (KRaft Mode)...
echo ==========================================

cd /d C:\kafka
start cmd /k bin\windows\kafka-server-start.bat config\kraft\server.properties

echo Waiting for Kafka to initialize...
timeout /t 15

REM ------------------------------------------
REM Load Environment Variables
REM ------------------------------------------
cd /d H:\Java\0-STS-432\fitness-microservices

echo Loading environment variables from .env...

for /f "usebackq delims=" %%i in (`type .env ^| findstr /v "^#"`) do (
    set "%%i"
)

echo ==========================================
echo Starting Configuration Server...
echo ==========================================
cd configuration-server
start cmd /k mvn spring-boot:run

echo Waiting for Config Server...
timeout /t 20

echo ==========================================
echo Starting Eureka Server...
echo ==========================================
cd ../eureka-server
start cmd /k mvn spring-boot:run

echo Waiting for Eureka Server...
timeout /t 10

REM ------------------------------------------
REM START BUSINESS SERVICES FIRST
REM ------------------------------------------

echo ==========================================
echo Starting User Service...
echo ==========================================
cd ../user-service
start cmd /k mvn spring-boot:run

echo Waiting for User Service to register...
timeout /t 10

echo ==========================================
echo Starting Activity Service...
echo ==========================================
cd ../activity-service
start cmd /k mvn spring-boot:run

echo ==========================================
echo Starting AI Service...
echo ==========================================
cd ../ai-service
start cmd /k mvn spring-boot:run

echo Waiting for all services to register in Eureka...
timeout /t 15

REM ------------------------------------------
REM START API GATEWAY LAST (CRITICAL)
REM ------------------------------------------

echo ==========================================
echo Starting API Gateway...
echo ==========================================
cd ../api-gateway
start cmd /k mvn spring-boot:run

echo ==========================================
echo All services started successfully
echo ==========================================

REM ------------------------------------------
REM NOTES:
REM ------------------------------------------
REM 1. Gateway must start LAST (depends on Eureka registry)
REM 2. Services must be UP before gateway routing works
REM 3. Adjust timeout if your system is slow
REM 4. Do NOT commit .env to Git
REM ------------------------------------------