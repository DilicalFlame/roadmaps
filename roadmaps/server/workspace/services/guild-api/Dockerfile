# Replace with a build for your chosen language. Keep it multi-stage,
# non-root, and minimal. Example shape:
#
#   FROM <builder> AS build
#   WORKDIR /src
#   COPY . .
#   RUN <build command>
#
#   FROM <minimal-base>
#   RUN adduser -S app || useradd -r app
#   USER app
#   COPY --from=build /src/out /app
#   EXPOSE 8080
#   ENTRYPOINT ["/app/guild-api"]
