Graph
```
deviceManagement/assignmentFilters
```
List existing Assignment Filters
```
GET https://graph.microsoft.com/beta/deviceManagement/assignmentFilters
```

Create Assignment Filter: GOC243: Windows Corporate Devices Only 
```
POST https://graph.microsoft.com/beta/deviceManagement/assignmentFilters
Content-Type: application/json
```
JSON
```
{
  "@odata.type": "#microsoft.graph.deviceAndAppManagementAssignmentFilter",
  "displayName": "GOC243: Windows Corporate Devices Only",
  "description": "Corporate Windows devices only",
  "platform": "windows10AndLater",
  "rule": "(device.deviceOwnership -eq \"Corporate\")",
  "roleScopeTags": [
    "0"
  ]
}

```
