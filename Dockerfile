# Build stage
FROM mcr.microsoft.com/dotnet/sdk:5.0 AS build
WORKDIR /src

# Copy solution and project files first for better layer caching
COPY ["TabibConnect-BackOffice.sln", "./"]
COPY ["TabibConnect-BackOffice/TabibConnect-BackOffice.csproj", "TabibConnect-BackOffice/"]
RUN dotnet restore "TabibConnect-BackOffice/TabibConnect-BackOffice.csproj"

# Copy remaining source files and publish
COPY . .
WORKDIR "/src/TabibConnect-BackOffice"
RUN dotnet publish "TabibConnect-BackOffice.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:5.0 AS final
WORKDIR /app

ENV ASPNETCORE_URLS=http://+:5000 \
    ASPNETCORE_ENVIRONMENT=Production

EXPOSE 5000

COPY --from=build /app/publish .
ENTRYPOINT ["dotnet", "TabibConnect-BackOffice.dll"]
