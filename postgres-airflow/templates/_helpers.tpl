{{- /*
Helpers for postgres-airflow chart.
fullname will NOT include Release.Name — only chart name (or fullnameOverride).
*/ -}}

{{- define "postgres-airflow.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "postgres-airflow.fullname" -}}
{{- if .Values.fullnameOverride }}
{{-   .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{-   include "postgres-airflow.name" . -}}
{{- end -}}
{{- end -}}
