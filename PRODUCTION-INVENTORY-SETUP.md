# Production Inventory — implementation plan

This document records the first production-team configuration plan for the Shelf web application fork. The initial deployment target is a private, cloud-hosted web app/PWA that staff can access from desktop and mobile browsers.

## Operating model

- One production inventory workspace.
- Team members sign in with individual accounts; do not use shared staff logins.
- Every physical item receives a unique asset record and QR label.
- Check-out and check-in actions record the responsible person, timestamp, condition, and optional production/job reference.
- Reservations are used to plan upcoming shoots and prevent conflicting bookings.
- Kits group frequently used bundles (for example, camera + lens + batteries, or wireless audio set + accessories).
- Track storage locations at a practical level: studio, equipment room, shelf/cabinet, and off-site/with crew.
- Keep an audit trail for custody changes, condition reports, and maintenance.

## Initial asset categories

1. Cameras and camera bodies
2. Lenses
3. Camera support (tripods, monopods, cages, rigs)
4. Video transmission and monitoring
5. Audio recorders, microphones, wireless systems, and accessories
6. Lighting (fixtures, modifiers, stands, power)
7. Grip and mounting
8. Computers, monitors, storage, and data accessories
9. Power (batteries, chargers, distribution)
10. Cables and adapters
11. Props and production supplies
12. Kits and cases

## Recommended asset fields

Use the built-in asset fields and custom fields where available. The operational minimum is:

- Asset name and unique inventory ID
- Category and manufacturer/model
- Serial number (when present)
- Condition (new, good, fair, needs repair, retired)
- Current location
- Current custodian / checked-out-to person
- Purchase date and replacement value (optional)
- Warranty expiry (optional)
- Included accessories / kit membership
- Notes, damage reports, and maintenance history

Avoid storing personal information beyond what is needed to identify the staff member responsible for an item.

## Checkout workflow

1. Staff member signs in.
2. Scan the QR label or search for the asset.
3. Confirm the item and condition.
4. Assign it to the staff member and, where useful, a production/job.
5. Set an expected return date for temporary loans.
6. On return, scan again, confirm condition, and close the custody record.
7. If damaged or incomplete, record a note and flag it for follow-up before making it available again.

## Roles

- Owner: workspace and billing/security administration.
- Admin: inventory setup, team access, locations, and reporting.
- Base/team member: day-to-day asset and booking operations according to the app's role permissions.
- Self-service: limited check-out/booking access where appropriate.

Validate the exact permission boundaries in the deployed version before onboarding the full team.

## Deployment and security checklist

- Use a dedicated Supabase project for this instance; do not connect it to a personal or unrelated production database.
- Keep database credentials, session secrets, SMTP credentials, and Supabase server secret keys in the hosting provider's encrypted secrets store. Never commit them to Git.
- Configure a stable HTTPS domain and set the app's public server URL to that domain.
- Disable open registration after the first owner account is established; invite staff individually.
- Configure transactional email before relying on invitations or password resets.
- Enable backups and test a restore before importing the real inventory.
- Restrict access to the application and database to authorized team members.
- Use the web app/PWA. The separate Companion mobile app has its own license terms and is not part of this initial deployment.

## Rollout sequence

1. Configure Supabase database, authentication, and storage.
2. Configure and deploy the web application to a private hosting environment.
3. Create the owner account and verify invitation, login, and password reset.
4. Configure categories, locations, and custom fields.
5. Pilot with a small set of equipment and printed QR labels.
6. Test checkout, return, booking conflicts, condition reporting, and exports.
7. Import the full inventory from a cleaned CSV.
8. Invite the wider team and publish a short checkout procedure.

## Licensing note

The Shelf web application is distributed under AGPL-3.0. If this modified web application is made available for remote network interaction, AGPL-3.0 section 13 requires users interacting with it remotely to be offered access to the Corresponding Source of the modified version. Preserve upstream copyright and license notices. The Companion app directory is excluded from AGPL-3.0 and has a separate license; it is excluded from this project plan.
