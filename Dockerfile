FROM golang:1.27.5@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS builder
WORKDIR /src

COPY ./go.mod ./
COPY ./go.sum ./
RUN go mod download && go mod verify

COPY ./main.go ./
COPY ./cmd ./cmd
COPY ./template ./template
COPY ./config ./config
COPY ./runner ./runner
COPY ./types ./types
COPY ./jsonpath ./jsonpath
COPY ./structutil ./structutil
COPY ./filesystem ./filesystem
COPY ./kustomize ./kustomize
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /cron-workflow-replicator .

FROM scratch
COPY --from=builder /cron-workflow-replicator /cron-workflow-replicator
USER 65532:65532
CMD ["/cron-workflow-replicator"]
