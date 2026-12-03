FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /source
COPY ServerDB_Completed.csproj ./
RUN dotnet restore ServerDB_Completed.csproj
COPY . .
RUN dotnet publish ServerDB_Completed.csproj -c Release -o /out --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:8.0
WORKDIR /app
COPY --from=build /out ./
EXPOSE 8080
ENTRYPOINT ["dotnet", "ServerDB_Completed.dll"]
