# Stage 1: Build & Publish with .NET 10 SDK
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Copy project file and restore dependencies
COPY ["StudentPlacementManagement.csproj", "./"]
RUN dotnet restore "StudentPlacementManagement.csproj"

# Copy full application code and publish
COPY . .
RUN dotnet publish "StudentPlacementManagement.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Stage 2: Runtime Image
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app
EXPOSE 8080

ENV ASPNETCORE_URLS=http://+:8080
ENV ASPNETCORE_ENVIRONMENT=Production
ENV DatabaseProvider=Sqlite

# Copy published application binaries
COPY --from=build /app/publish .

# Copy existing SQLite database and upload assets
COPY StudentPlacementManagement.db ./StudentPlacementManagement.db
COPY wwwroot/uploads ./wwwroot/uploads

# Ensure read/write permissions for SQLite database and resume uploads
USER root
RUN chmod -R 777 /app
USER $APP_UID

ENTRYPOINT ["dotnet", "StudentPlacementManagement.dll"]
