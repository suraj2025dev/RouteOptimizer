# Builds the API. Context: the repository root (docker compose sets it).
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY backend/ backend/
RUN dotnet publish backend/src/RouteOptimizer.Api -c Release -o /out

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /out .
# The voice volume takes this folder's owner on first use, so the app can write recordings.
RUN mkdir -p /data/voice /data/pod && chown app /data/voice /data/pod
USER app
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080
ENTRYPOINT ["dotnet", "RouteOptimizer.Api.dll"]
