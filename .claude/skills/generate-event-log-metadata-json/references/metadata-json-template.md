# Metadata JSON Template

Base JSON skeleton. Copy the `fileFormat` block verbatim from an existing file (e.g. `ApexCallout-v67.0.json`):

```json
{
    "fileFormat": {
        "charsetName": "UTF-8",
        "fieldsEnclosedBy": "\"",
        "fieldsDelimitedBy": ",",
        "linesTerminatedBy": "\n",
        "numberOfLinesToIgnore": 1
    },
    "objects": [
        {
            "connector": "API",
            "description": "<EventType>",
            "fullyQualifiedName": "<EventType>",
            "label": "<EventType>",
            "name": "<EventType>",
            "fields": []
        }
    ]
}
```

Each field entry always has `description`/`fullyQualifiedName`/`label` equal to `name`, and `isSystemField`/`isUniqueId`/`isMultiValue` set to `false`. Then, by inferred type (key order matters — match it exactly):

- **Text**: `type, name, description, fullyQualifiedName, label, isSystemField, isUniqueId, precision (255|4000), defaultValue (""), isMultiValue`
- **Numeric**: `type, name, description, fullyQualifiedName, label, isSystemField, isUniqueId, scale (0|3), precision (18), defaultValue ("0"), isMultiValue`
- **Date**: `type, name, description, fullyQualifiedName, label, isSystemField, isUniqueId, defaultValue (""), isMultiValue, format ("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'")`
