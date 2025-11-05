{{- /*
Helpers for postgres-iceberg chart.
fullname will NOT include Release.Name — only chart name (or fullnameOverride).
*/ -}}

{{- define "postgres-iceberg.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "postgres-iceberg.fullname" -}}
{{- if .Values.fullnameOverride }}
{{-   .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{-   include "postgres-iceberg.name" . -}}
{{- end -}}
{{- end -}}
