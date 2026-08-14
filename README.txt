V37 — Sydney PDF visual fix
- Sydney destination artwork is now embedded as PNG data, not SVG.
- This is specifically to ensure html2canvas + jsPDF captures the Sydney visual in the downloaded A5 PDF.
- No external Sydney image request is used.
- V35 functionality is retained.
Run Start Doctor Calendar.bat, generate World Tourist Places, and download the A5 PDF.
