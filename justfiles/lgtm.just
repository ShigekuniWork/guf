default:
    @just --list lgtm

# Start the stack in the background and wait until it is ready.
up:
    grafana-lgtm up --detach --wait

# Stop the stack and keep its stored data.
stop:
    grafana-lgtm stop
