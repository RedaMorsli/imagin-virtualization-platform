# Storage

The **Storage** tab holds the project's files: datasets, configuration files, model weights, notes. Files are stored in the platform's S3-compatible object storage ([MinIO](https://min.io)), in one bucket per project. Only project members can see them.

![Project storage](../assets/screenshots/storage-list.png)

Each row shows the file name, its size and a **Delete** button.

## Upload a file

1. Click **Upload**.
2. Pick a file in your browser's file dialog.

The file is uploaded and the list refreshes. A file with the same name as an existing one replaces it.

## Delete a file

Click **Delete** on the file's row. The file is removed from object storage right away. **This cannot be undone.**

## Use the API

Storage is also available through the [REST API](../reference/api.md), which is handy for large files or scripts:

```bash
# upload
curl -s https://imagin.example.edu/api/storage/upload \
  -H "Authorization: Bearer $TOKEN" \
  -F project_id=2 -F file=@training-data.csv

# list
curl -s "https://imagin.example.edu/api/storage/files?project_id=2" \
  -H "Authorization: Bearer $TOKEN"

# delete
curl -s -X DELETE https://imagin.example.edu/api/storage/file \
  -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' \
  -d '{"project_id": 2, "object_name": "training-data.csv"}'
```
