# Kube-App — application de KubeQuest2 (groupe 47)

Compteur de visites en Laravel 8 (PHP 8.2) avec une base MySQL :
`/` affiche le total, `/api/counter/add` l'incremente, `/api/counter/count` le lit.

Ce depot est l'un des 2 depots GitOps du projet ; l'infrastructure est dans
[Kube-Infras](https://github.com/Faithgg/Kube-Infras). Argo CD deploie :

| Dossier | Contenu | Application Argo CD |
|---|---|---|
| `helm/kube-app/` | Chart Helm de l'application (Deployment, Service, Ingress, migrations) | `kube-app` |
| `helm/mysql/values.yaml` | Valeurs du chart officiel Oracle `mysql-innodbcluster` | `kube-app-db` |
| `build/` | Construction de l'image ARM64 dans le cluster (BuildKit) | — |

URL : https://app.51-24-207-119.sslip.io

## Livrer une nouvelle version

1. Commit + push du code.
2. Sur kube-1 : `bash build.sh 1.0.1` construit `kube-app:1.0.1` et la pousse dans le
   registry prive (`registry.51-24-207-119.sslip.io`, authentifie).
3. Changer `image.tag` dans `helm/kube-app/values.yaml`, commit + push : Argo CD lance les
   migrations (hook PreSync) puis remplace les pods un par un.

## Secrets

Aucun secret dans Git. Generes dans le cluster par Ansible (namespace `kube-app`) :
`kube-app-env` (APP_KEY, DB_PASSWORD), `mysql-root` (compte root MySQL),
`registry-cred` (acces au registry).

## En local (docker-compose)

`docker compose up` reste possible pour developper ; les mots de passe du fichier
`docker-compose.yaml` ne servent qu'en local.
