from pathlib import Path
from time import sleep


def sync_dashboards(apps: Path, dashboards: Path) -> None:
    expected = set()
    # Mirror apps/<project>/dashboards/**/*.json into Grafana's project folders.
    for source in apps.glob("*/monitoring/dashboards/**/*.json"):
        if not source.is_file() or not source.resolve().is_relative_to(apps):
            continue

        project, _, *relative = source.relative_to(apps).parts
        target = dashboards.joinpath(project, *relative)
        expected.add(target)
        try:
            content = source.read_bytes()
        except FileNotFoundError:
            # An editor can replace a file while we are scanning it.
            continue
        if target.is_file() and target.read_bytes() == content:
            continue

        target.parent.mkdir(parents=True, exist_ok=True)
        temporary = target.with_suffix(".tmp")
        temporary.write_bytes(content)
        temporary.replace(target)

    for target in dashboards.rglob("*.json"):
        if target not in expected:
            target.unlink(missing_ok=True)


if __name__ == "__main__":
    while True:
        sync_dashboards(Path("/apps"), Path("/dashboards"))
        sleep(2)
