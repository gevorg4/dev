{{- define "iceberg-rest.name" -}}
iceberg-rest
{{- end -}}

{{- define "iceberg-rest.fullname" -}}
{{ include "iceberg-rest.name" . }}
{{- end -}}
