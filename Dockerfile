FROM mcr.microsoft.com/dotnet/sdk:9.0 AS base
WORKDIR /src
COPY ./WebApi ./WebApi
COPY ./Application ./Application
COPY ./Domain ./Domain
COPY ./Infrastructure ./Infrastructure
COPY ./WebApi/WebApi.csproj ./WebApi/WebApi.csproj
WORKDIR "/src/WebApi"
RUN dotnet restore "WebApi.csproj"
RUN dotnet build "WebApi.csproj" -c Release -o /app/build

# Publish stage
FROM base AS publish
RUN dotnet publish "WebApi.csproj" -c Release -o /app/publish /p:UserAppHost=false

# Runtime stage
FROM mcr.microsoft.com/dotnet/sdk:9.0-alpine AS final
WORKDIR /app
EXPOSE 8080
COPY --from=publish /app/publish .
ENTRYPOINT [ "dotnet","WebApi.dll" ]

