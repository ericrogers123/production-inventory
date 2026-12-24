# Production Inventory

A lightweight equipment register and checkout tool for production teams. This is an independent app inspired by common asset-management workflows; it does not use Shelf's codebase.

## Run it
Open `index.html` in a modern browser. No build step or server is required.

## Included in this first prototype
- Equipment register with category, serial number, location, condition and notes
- Check-out / check-in with team member and due date
- Overview metrics and recent activity
- Team member list
- Search and status/category filters
- CSV export
- Printable QR asset labels

## Current prototype limitation
Data is stored in the browser's local storage. It is a single-browser prototype, not yet a shared multi-user system. Team-wide accounts, permissions, cloud database sync, reservations, and server-side audit history are the next implementation phase. Do not use this prototype as the sole record of valuable equipment until cloud persistence and backups are enabled.
