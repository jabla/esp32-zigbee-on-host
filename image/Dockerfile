# The official Zigbee2MQTT app image with the patched zigbee-on-host dist.
# Build contexts: image/ (default), dist (zoh/dist). BASE and ZOH come from bases.env.
ARG BASE
FROM ${BASE} AS base

FROM base
ARG ZOH
# fails the build if the base has no zigbee-on-host at ZOH
COPY --from=base ${ZOH}/package.json ${ZOH}/package.json
COPY --from=dist . ${ZOH}/dist

# without it the setup page redirects to localhost, which is not reachable over ingress
ENV Z2M_ONBOARD_NO_REDIRECT=1
