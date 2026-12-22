# ShopCalc (CSC418 final lab)

Aiza Resham, FA23-BSE-022, so N = 22.

| Parameter | Value |
|---|---|
| Application port | 8022 |
| Formula | score(x) = 6x + 9 |
| HighCPU threshold | 70% |
| Scrape interval | 15s |
| Image and container | shopcalc-22 |

## How it fits together

1. Every push to `main` runs GitHub Actions: tests, then an amd64/arm64 image build.
2. Jenkins polls the repository, builds, tests, waits for approval, deploys and smoke tests.
3. Ansible installs node_exporter and Prometheus, which watch the server and the app.

## Useful commands

```
mvn test
sudo bash scripts/setup-ec2.sh
ansible-playbook ansible/monitoring.yml
curl "http://localhost:8022/score?x=5"     # 39
```
