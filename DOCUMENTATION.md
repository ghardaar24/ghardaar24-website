# Ghardaar24 Documentation

This document provides comprehensive documentation for the Ghardaar24 real estate platform.

---

## Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Database Schema](#database-schema)
3. [API Reference](#api-reference)
4. [Components](#components)
5. [Styling Guide](#styling-guide)
6. [Authentication](#authentication)
7. [Troubleshooting](#troubleshooting)

---

## Architecture Overview

Ghardaar24 follows a modern Next.js 16 architecture with the App Router pattern.

### Core Technologies

| Layer      | Technology            | Purpose                     |
| ---------- | --------------------- | --------------------------- |
| Frontend   | React 19 + Next.js 16 | UI rendering and routing    |
| Styling    | Tailwind CSS 4        | Utility-first CSS framework |
| Backend    | Supabase              | Database, Auth, and Storage |
| Animations | Framer Motion         | Smooth UI transitions       |

### Application Flow

```
┌─────────────────────────────────────────────────────────────┐
│                      Next.js App Router                      │
├─────────────────────────────────────────────────────────────┤
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  │
│  │  Public     │  │  Property   │  │  Admin Dashboard    │  │
│  │  Pages      │  │  Details    │  │  (Protected)        │  │
│  └──────┬──────┘  └──────┬──────┘  └──────────┬──────────┘  │
│         │                │                     │             │
│         └────────────────┼─────────────────────┘             │
│                          │                                   │
│                    ┌─────▼─────┐                             │
│                    │  Supabase │                             │
│                    │  Client   │                             │
│                    └─────┬─────┘                             │
└──────────────────────────┼───────────────────────────────────┘
                           │
              ┌────────────┼────────────┐
              │            │            │
        ┌─────▼─────┐ ┌────▼────┐ ┌─────▼─────┐
        │ PostgreSQL │ │  Auth   │ │  Storage  │
        │  Database  │ │         │ │  (Images) │
        └───────────┘ └─────────┘ └───────────┘
```

---

## Database Schema

### Properties Table

Stores all property listings with their details.

| Column              | Type        | Description                                        |
| ------------------- | ----------- | -------------------------------------------------- |
| `id`                | UUID        | Primary key                                        |
| `title`             | TEXT        | Property title                                     |
| `description`       | TEXT        | Detailed description                               |
| `price`             | BIGINT      | Price in INR                                       |
| `min_price`         | BIGINT      | Minimum price (for price range)                    |
| `max_price`         | BIGINT      | Maximum price (for price range)                    |
| `state`             | TEXT        | State name                                         |
| `city`              | TEXT        | City name                                          |
| `area`              | TEXT        | Area/Locality                                      |
| `address`           | TEXT        | Full address                                       |
| `property_type`     | TEXT        | apartment, house, villa, plot, commercial          |
| `listing_type`      | TEXT        | sale, rent, or resale                              |
| `images`            | TEXT[]      | Array of image URLs                                |
| `video_urls`        | TEXT[]      | Array of video URLs                                |
| `amenities`         | TEXT[]      | Array of amenities                                 |
| `brochure_urls`     | TEXT[]      | Array of brochure URLs                             |
| `featured`          | BOOLEAN     | Featured listing flag                              |
| `status`            | TEXT        | active, sold, rented, inactive                     |
| `builder_name`      | TEXT        | Builder or developer name                          |
| `floor_plan_url`    | TEXT        | Floor plan image URL                               |
| `land_parcel`       | NUMERIC     | Land parcel size                                   |
| `towers`            | NUMERIC     | Number of towers                                   |
| `floors`            | TEXT        | Floor information                                  |
| `config`            | TEXT        | Property configuration                             |
| `carpet_area`       | TEXT        | Carpet area details                                |
| `rera_no`           | TEXT        | RERA registration number                           |
| `rera_possession`   | TEXT        | RERA possession date                               |
| `possession_status` | TEXT        | Current possession status                          |
| `target_possession` | TEXT        | Target possession date                             |
| `litigation`        | BOOLEAN     | Litigation flag                                    |
| `owner_name`        | TEXT        | Property owner's name (for user submissions)       |
| `owner_phone`       | TEXT        | Property owner's phone (for user submissions)      |
| `owner_email`       | TEXT        | Property owner's email (for user submissions)      |
| `approval_status`   | TEXT        | pending, approved, rejected (for user submissions) |
| `submitted_by`      | UUID        | User ID who submitted (nullable)                   |
| `submission_date`   | TIMESTAMPTZ | Date of submission                                 |
| `approval_date`     | TIMESTAMPTZ | Date of approval                                   |
| `rejection_reason`  | TEXT        | Reason for rejection (if rejected)                 |
| `property_age`      | TEXT        | Age of the property (for resale properties)        |
| `cp_slab`           | TEXT        | Channel partner commission slab                    |
| `created_at`        | TIMESTAMPTZ | Creation timestamp                                 |
| `updated_at`        | TIMESTAMPTZ | Last update timestamp                              |

### Inquiries Table

Stores customer inquiries submitted through contact forms.

| Column        | Type        | Description                      |
| ------------- | ----------- | -------------------------------- |
| `id`          | UUID        | Primary key                      |
| `property_id` | UUID        | Reference to property (nullable) |
| `name`        | TEXT        | Customer name                    |
| `email`       | TEXT        | Customer email                   |
| `phone`       | TEXT        | Customer phone                   |
| `message`     | TEXT        | Inquiry message                  |
| `inquiry_type`| TEXT        | property, home_loan, interior_design |
| `service_details`| JSONB     | Service-specific details (JSON)  |
| `state`       | TEXT        | Customer's state                 |
| `city`        | TEXT        | Customer's city                  |
| `created_at`  | TIMESTAMPTZ | Submission timestamp             |

### User Profiles Table

Stores registered user information.

| Column       | Type        | Description                |
| ------------ | ----------- | -------------------------- |
| `id`         | UUID        | Primary key (matches auth) |
| `name`       | TEXT        | User's full name           |
| `phone`      | TEXT        | Phone number (unique)      |
| `email`      | TEXT        | Email address (unique)     |
| `created_at` | TIMESTAMPTZ | Registration timestamp     |

### Admins Table

Stores admin login credentials (separate from user auth).

| Column       | Type        | Description        |
| ------------ | ----------- | ------------------ |
| `id`         | UUID        | Primary key (matches auth) |
| `email`      | TEXT        | Admin email                |
| `name`       | TEXT        | Admin name                 |
| `profile_picture_url` | TEXT | URL to profile picture    |
| `created_at` | TIMESTAMPTZ | Creation timestamp         |

### Staff Table (crm_staff)

Stores staff details for the CRM portal.

| Column                    | Type    | Description                              |
| ------------------------- | ------- | ---------------------------------------- |
| `id`                      | UUID    | Primary key (matches auth)               |
| `email`                   | TEXT    | Staff email                              |
| `name`                    | TEXT    | Staff name                               |
| `is_active`               | BOOLEAN | Access control flag                      |
| `can_manage_properties`   | BOOLEAN | Permission to manage properties          |
| `can_generate_invoices`   | BOOLEAN | Permission to generate invoices          |
| `can_add_sheets`          | BOOLEAN | Permission to create new CRM sheets      |
| `profile_picture_url`     | TEXT    | URL to profile picture                   |

### CRM Sheets (crm_sheets)

Stores sheet metadata for organizing imported client data.

| Column       | Type        | Description                   |
| ------------ | ----------- | ----------------------------- |
| `id`         | UUID        | Primary key                   |
| `name`       | TEXT        | Sheet name (unique)           |
| `description`| TEXT        | Optional sheet description    |
| `created_at` | TIMESTAMPTZ | Creation timestamp            |
| `created_by` | UUID        | Admin who created the sheet   |
| `created_by_staff` | UUID  | Staff who created the sheet (if applicable) |

### CRM Sheets Access (crm_sheet_access)

Maps staff members to specific CRM sheets.

| Column     | Type | Description              |
| ---------- | ---- | ------------------------ |
| `id`       | UUID | Primary key              |
| `staff_id` | UUID | Reference to `crm_staff` |
| `sheet_id` | UUID | Reference to `crm_sheets`|

### CRM Inquiry Access (crm_inquiry_access)

Links staff members to inquiry types they are permitted to view.

| Column        | Type | Description                                                      |
| ------------- | ---- | ---------------------------------------------------------------- |
| `id`          | UUID | Primary key                                                      |
| `staff_id`    | UUID | Reference to `crm_staff`                                         |
| `inquiry_type`| TEXT | Type of inquiry: property, home_loan, interior_design, vastu_consultation |
| `granted_by`  | UUID | Admin who granted access                                         |
| `granted_at`  | TIMESTAMPTZ | When access was granted                                   |

### CRM Clients Table (crm_clients)

Stores client information for the CRM system.

| Column              | Type        | Description                         |
| ------------------- | ----------- | ----------------------------------- |
| `id`                | UUID        | Primary key                         |
| `client_name`       | TEXT        | Client's full name                  |
| `customer_number`   | TEXT        | Unique customer identification number |
| `phone`             | TEXT        | Client's phone number               |
| `email`             | TEXT        | Client's email address              |
| `lead_stage`        | TEXT        | follow_up_req, dnp, disqualified, callback_required, natc, visit_booked, call_after_1_2_months, vdnb |
| `lead_type`         | TEXT        | Type of lead (hot, warm, cold)      |
| `lead_source`       | TEXT        | Source of the lead                  |
| `property_type`     | TEXT        | Interested property type            |
| `budget`            | TEXT        | Client's budget                     |
| `location`          | TEXT        | Preferred location                  |
| `facing`            | TEXT        | Property facing preference          |
| `expected_visit`    | DATE        | Expected visit date                 |
| `assigned_to`       | UUID        | Staff member assigned               |
| `added_by`          | UUID        | User/Staff who added the lead       |
| `sheet_id`          | UUID        | Reference to CRM sheet              |
| `created_at`        | TIMESTAMPTZ | Creation timestamp                  |
| `updated_at`        | TIMESTAMPTZ | Last update timestamp               |

### CRM Calling Notes (crm_calling_notes)

One row per call note. RLS: admins manage all notes; staff read only their own and admins' notes, and add only their own.

| Column        | Type        | Description                                   |
| ------------- | ----------- | --------------------------------------------- |
| `id`          | UUID        | Primary key                                   |
| `client_id`   | UUID        | Reference to `crm_clients` (cascade delete)   |
| `comment`     | TEXT        | Note text                                     |
| `author_id`   | UUID        | Auth user who wrote it                        |
| `author_role` | TEXT        | admin, staff, or NULL if unknown (admin-only) |
| `author_name` | TEXT        | Display name                                  |
| `created_at`  | TIMESTAMPTZ | When it was written                           |

### Locations Table

Stores state/city combinations for location dropdown filtering.

| Column       | Type        | Description                |
| ------------ | ----------- | -------------------------- |
| `id`         | UUID        | Primary key                |
| `state`      | TEXT        | State name                 |
| `city`       | TEXT        | City name                  |
| `is_active`  | BOOLEAN     | Whether location is active |
| `created_at` | TIMESTAMPTZ | Creation timestamp         |

> **Note**: State and city are stored together with a unique constraint on the combination.

### Invoices Table

Stores generated invoice history.

| Column          | Type        | Description                          |
| --------------- | ----------- | ------------------------------------ |
| `id`            | UUID        | Primary key                          |
| `invoice_no`    | TEXT        | Invoice number                       |
| `date`          | TEXT        | Invoice date                         |
| `customer_name` | TEXT        | Customer name                        |
| `project_name`  | TEXT        | Project name                         |
| `total_amount`  | BIGINT      | Total invoice amount                 |
| `invoice_data`  | JSONB       | Full invoice details (line items)    |
| `created_by`    | UUID        | User who created the invoice         |
| `created_at`    | TIMESTAMPTZ | Creation timestamp                   |
| `updated_at`    | TIMESTAMPTZ | Last update timestamp                |

### Site Visits Table

Stores staff site visit records with photo proof.

| Column           | Type        | Description                  |
| ---------------- | ----------- | ---------------------------- |
| `id`             | UUID        | Primary key                  |
| `staff_id`       | UUID        | Reference to `crm_staff` (nullable) |
| `admin_id`       | UUID        | Reference to `admins` (nullable) |
| `property_title` | TEXT        | Property visited             |
| `location`       | TEXT        | Visit location               |
| `client_name`    | TEXT        | Name of the client visiting  |
| `client_mobile`  | TEXT        | Mobile number of the client  |
| `visit_date`     | DATE        | Date of visit                |
| `notes`          | TEXT        | Optional visit notes         |
| `visit_time`     | TIME        | Time of the site visit       |
| `photo_url`      | TEXT        | Photo proof URL              |
| `created_at`     | TIMESTAMPTZ | Creation timestamp           |

### Staff Tasks (staff_tasks)

Tasks assigned by admins to staff members.

| Column       | Type        | Description                                      |
| ------------ | ----------- | ------------------------------------------------ |
| `id`         | UUID        | Primary key                                      |
| `title`      | TEXT        | Task title                                       |
| `description`| TEXT        | Task details                                     |
| `assigned_to`| UUID        | User/Admin/Staff assigned (`auth.users`)         |
| `assigned_by`| UUID        | Admin who assigned the task                      |
| `priority`   | TEXT        | low, medium, high                                |
| `status`     | TEXT        | pending, in_progress, completed                  |
| `due_date`   | DATE        | Date task is due                                 |
| `due_time`   | TIME        | Time task is due                                 |
| `client_id`  | UUID        | Related CRM client for this task (nullable)      |
| `completed_at`| TIMESTAMPTZ | When the task was marked completed              |
| `created_at` | TIMESTAMPTZ | Creation timestamp                               |

### Revenue Entries Table (revenue_entries)

Stores admin-logged earnings and expenses for financial tracking.

| Column        | Type        | Description                                         |
| ------------- | ----------- | --------------------------------------------------- |
| `id`          | UUID        | Primary key                                         |
| `type`        | TEXT        | Entry type (e.g. Earning, Expense, or custom value) |
| `amount`      | NUMERIC     | Amount in INR (must be > 0)                         |
| `description` | TEXT        | Optional note or context                            |
| `category`    | TEXT        | Category (e.g. Commission, Salaries, or custom)     |
| `date`        | DATE        | Date of the transaction                             |
| `created_at`  | TIMESTAMPTZ | Record creation timestamp                           |

> **Access**: Admin-only via RLS policy. Staff cannot read or write revenue entries.

### CRM Activity Logs (crm_activity_logs)

Audit log of all staff actions on CRM clients.

| Column       | Type        | Description                               |
| ------------ | ----------- | ----------------------------------------- |
| `id`         | UUID        | Primary key                               |
| `staff_id`   | UUID        | Staff who made the change                 |
| `staff_name` | TEXT        | Staff name at time of action              |
| `client_id`  | UUID        | Client that was modified                  |
| `client_name`| TEXT        | Client name at time of action             |
| `sheet_id`   | UUID        | Optional sheet context                    |
| `sheet_name` | TEXT        | Optional sheet name                       |
| `action_type`| TEXT        | 'update_field', 'add_comment' etc.        |
| `field_changed`| TEXT      | Field modified (e.g., 'lead_stage')       |
| `old_value`  | TEXT        | Value before change                       |
| `new_value`  | TEXT        | Value after change                        |
| `created_at` | TIMESTAMPTZ | When action occurred                      |

---

## API Reference

### Supabase Client

The Supabase clients are initialized in `lib/supabase.ts`. There are two clients that share the same Supabase project, but use separate auth storage keys so admin and user sessions are independent:

```typescript
import { createClient } from "@supabase/supabase-js";

const url = process.env.NEXT_PUBLIC_SUPABASE_URL!;
const anon = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!;

export const supabase = createClient(url, anon, {
  auth: { storageKey: "ghardaar-user-auth", persistSession: true },
});

export const supabaseAdmin = createClient(url, anon, {
  auth: { storageKey: "ghardaar-admin-auth", persistSession: true },
});
```

### Environment Variables

Minimum required:

```env
NEXT_PUBLIC_SUPABASE_URL=your_supabase_project_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_supabase_anon_key
```

Optional (features that require server-side credentials):

```env
# AI descriptions (app/api/generate-description)
GEMINI_API_KEY=your_gemini_api_key

# Google Sheets logging (app/api/log-to-sheets)
GOOGLE_SHEETS_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n"
GOOGLE_SHEETS_CLIENT_EMAIL=service-account@project.iam.gserviceaccount.com
GOOGLE_SHEETS_SPREADSHEET_ID=your_spreadsheet_id
```

### Lib Utilities

| Utility          | Path                    | Description                            |
| ---------------- | ----------------------- | -------------------------------------- |
| `supabase`       | `lib/supabase.ts`       | Supabase client configuration + types  |
| `auth`           | `lib/auth.tsx`          | User authentication context provider   |
| `admin-auth`     | `lib/admin-auth.tsx`    | Admin authentication context provider  |
| `staff-auth`     | `lib/staff-auth.tsx`    | Staff authentication context provider  |
| `google-sheets`  | `lib/google-sheets.ts`  | Google Sheets logging integration      |
| `seo`            | `lib/seo.ts`            | SEO configuration and metadata         |
| `motion`         | `lib/motion.tsx`        | Animation utilities with Framer Motion |
| `rate-limit`     | `lib/rate-limit.ts`     | API rate limiting utilities            |
| `amenityIcons`   | `lib/amenityIcons.ts`   | Amenity icon mappings                  |
| `indian-cities`  | `lib/indian-cities.ts`  | State and city data for India          |
| `logger`         | `lib/logger.ts`         | Dev-only logger utility                |
| `utils`          | `lib/utils.ts`          | General helper functions               |

### Common Queries

#### Fetch All Active Properties

```typescript
const { data, error } = await supabase
  .from("properties")
  .select("*")
  .eq("status", "active")
  .order("created_at", { ascending: false });
```

#### Fetch Featured Properties

```typescript
const { data, error } = await supabase
  .from("properties")
  .select("*")
  .eq("featured", true)
  .eq("status", "active");
```

#### Fetch Property by ID

```typescript
const { data, error } = await supabase
  .from("properties")
  .select("*")
  .eq("id", propertyId)
  .single();
```

#### Submit Inquiry

```typescript
const { error } = await supabase.from("inquiries").insert({
  property_id: propertyId,
  name: formData.name,
  email: formData.email,
  phone: formData.phone,
  message: formData.message,
});
```

#### Filter Properties

```typescript
let query = supabase.from("properties").select("*").eq("status", "active");

if (area) query = query.eq("area", area);
if (propertyType) query = query.eq("property_type", propertyType);
if (listingType) query = query.eq("listing_type", listingType);
if (minPrice) query = query.gte("price", minPrice);
if (maxPrice) query = query.lte("price", maxPrice);
if (possession) query = query.ilike("possession_status", `%${possession}%`);

const { data, error } = await query;
```

---

## Components

### Public Components

| Component                | Path                                    | Description                                |
| ------------------------ | --------------------------------------- | ------------------------------------------ |
| `Header`                 | `components/Header.tsx`                 | Navigation header with mobile menu         |
| `Footer`                 | `components/Footer.tsx`                 | Site footer with social links              |
| `PropertyCard`           | `components/PropertyCard.tsx`           | Property listing card                      |
| `PropertyFilters`        | `components/PropertyFilters.tsx`        | Search and filter form with state/city     |
| `PriceRangeInput`        | `components/PriceRangeInput.tsx`        | Min/Max price range input component        |
| `PropertySectionNavbar`  | `components/PropertySectionNavbar.tsx`  | Property detail section navigation         |
| `ImageGallery`           | `components/ImageGallery.tsx`           | Property image gallery                     |
| `ContactForm`            | `components/ContactForm.tsx`            | Inquiry submission form                    |
| `ConsultationFormModal`  | `components/ConsultationFormModal.tsx`  | Vastu/service consultation form modal      |
| `EMICalculator`          | `components/EMICalculator.tsx`          | EMI calculator widget                      |
| `MortgageCalculator`     | `components/MortgageCalculator.tsx`     | Detailed mortgage/loan calculator          |
| `ROICalculator`          | `components/ROICalculator.tsx`          | Investment ROI analysis calculator         |
| `WhyChooseUs`            | `components/WhyChooseUs.tsx`            | Value propositions                         |
| `TrustIndicators`        | `components/TrustIndicators.tsx`        | Trust badges                               |
| `FloatingWhatsApp`       | `components/FloatingWhatsApp.tsx`       | WhatsApp chat button                       |
| `AgentProfile`           | `components/AgentProfile.tsx`           | Agent details with integrated contact form |
| `InquiryCTA`             | `components/InquiryCTA.tsx`             | Call to action for inquiries               |
| `ScrollToButton`         | `components/ScrollToButton.tsx`         | Button to scroll to specific section       |
| `LoginModal`             | `components/LoginModal.tsx`             | User login/signup modal with forgot pass   |
| `PropertyAuthGuard`      | `components/PropertyAuthGuard.tsx`      | Auth protection for property pages         |
| `PropertyDetailsClient`  | `components/PropertyDetailsClient.tsx`  | Client-side property details wrapper       |
| `HomeClient`             | `components/HomeClient.tsx`             | Client-side homepage components            |
| `ReadMoreText`           | `components/ReadMoreText.tsx`           | Expandable read more text component        |
| `IntroTour`              | `components/IntroTour.tsx`              | Interactive onboarding tour (Intro.js)     |

### Admin Components

| Component          | Path                                  | Description                        |
| ------------------ | ------------------------------------- | ---------------------------------- |
| `AdminLayout`      | `components/AdminLayout.tsx`          | Admin dashboard layout             |
| `AdminCheckbox`    | `components/admin/AdminCheckbox.tsx`  | Reusable admin checkbox component  |
| `InvoiceGenerator` | `components/admin/InvoiceGenerator.tsx`| Shared invoice generator component |

### Pages

| Page                    | Path                                      | Description                                |
| ----------------------- | ----------------------------------------- | ------------------------------------------ |
| Home                    | `app/page.tsx`                            | Landing page with hero and features        |
| Properties              | `app/properties/page.tsx`                 | Property listings with filters             |
| Property Details        | `app/properties/[id]/page.tsx`            | Individual property page                   |
| Submit Property         | `app/properties/submit/page.tsx`          | User property submission form              |
| User Dashboard          | `app/dashboard/page.tsx`                  | User's submitted properties overview       |
| Real Estate Guide       | `app/real-estate-guide/page.tsx`          | Educational guide on real estate           |
| Calculators             | `app/calculators/page.tsx`                | Financial calculators (EMI, Mortgage, ROI) |
| Downloads               | `app/downloads/page.tsx`                  | Public downloads & resources               |
| Home Loans              | `app/services/home-loans/page.tsx`        | Home loans service information             |
| Interior Design         | `app/services/interior-design/page.tsx`   | Interior design service information        |
| Vastu Consultation      | `app/services/vastu-consultation/page.tsx`| Vastu consultation service information     |
| Staff Login             | `app/staff/login/page.tsx`                | Staff authentication page                  |
| Staff CRM               | `app/staff/crm/page.tsx`                  | Staff CRM dashboard                        |
| Staff Tasks             | `app/staff/tasks/page.tsx`                | Assigned task management                   |
| Staff Site Visits       | `app/staff/site-visits/page.tsx`          | Record site visits with photo proof        |
| Staff Inquiries         | `app/staff/inquiries/page.tsx`            | Assigned inquiries management              |
| Staff Properties        | `app/staff/properties/page.tsx`           | Property management (permission-gated)     |
| Staff Invoice Generator | `app/staff/invoice-generator/page.tsx`    | Invoice generator (permission-gated)       |
| Admin Dashboard         | `app/admin/page.tsx`                      | Admin overview and statistics              |
| Admin Login             | `app/admin/login/page.tsx`                | Admin authentication page                  |
| Admin Forgot Password   | `app/admin/forgot-password/page.tsx`      | Admin password reset request               |
| Admin Reset Password    | `app/admin/reset-password/page.tsx`       | Admin password reset confirmation          |
| Manage Properties       | `app/admin/properties/page.tsx`           | Property CRUD operations                   |
| Property Approvals      | `app/admin/approvals/page.tsx`            | Review/approve user-submitted properties   |
| Manage Locations        | `app/admin/locations/page.tsx`            | State and city management                  |
| Manage Inquiries        | `app/admin/inquiries/page.tsx`            | Inquiry management                         |
| Manage Leads            | `app/admin/leads/page.tsx`                | User leads management                      |
| CRM                     | `app/admin/crm/page.tsx`                  | Client Relationship Management             |
| CRM Analytics           | `app/admin/crm/analytics/page.tsx`        | CRM analytics dashboard (Recharts)         |
| CRM Activity Logs       | `app/admin/crm/logs/page.tsx`             | CRM activity log viewer                    |
| CRM Tasks               | `app/admin/tasks/page.tsx`                | Admin task management                      |
| Admin Site Visits       | `app/admin/site-visits/page.tsx`          | View and filter all staff site visits      |
| Invoice Generator       | `app/admin/invoice-generator/page.tsx`    | Generate professional invoices             |
| Manage Downloads        | `app/admin/downloads/page.tsx`            | Manage brochures & public downloads        |
| Revenue Tracking        | `app/admin/revenue/page.tsx`              | Log earnings & expenses, view net summary  |
| Revenue Analytics       | `app/admin/revenue/analytics/page.tsx`    | Charts: monthly bar, profit line, category pies |
| User Login              | `app/auth/login/page.tsx`                 | User authentication page                   |
| User Signup             | `app/auth/signup/page.tsx`                | User registration page                     |
| User Forgot Password    | `app/auth/forgot-password/page.tsx`       | User password reset request                |
| User Reset Password     | `app/auth/reset-password/page.tsx`        | User password reset confirmation           |
| Staff Management        | `app/admin/staff/page.tsx`                | Manage staff members (Admin only)          |
| Admin Settings          | `app/admin/settings/page.tsx`             | Admin settings and configuration           |

### API Routes

| Route                | Path                                     | Description                        |
| -------------------- | ---------------------------------------- | ---------------------------------- |
| Generate Description | `app/api/generate-description/route.ts`  | AI property description via Gemini |
| Log To Sheets        | `app/api/log-to-sheets/route.ts`         | Optional logging to Google Sheets  |
| Create Staff         | `app/api/create-staff/route.ts`          | Admin: Create new staff member     |
| Update Staff         | `app/api/update-staff/route.ts`          | Admin: Update staff details        |
| Delete Staff         | `app/api/delete-staff/route.ts`          | Admin: Delete staff member         |
| Get Excluded IDs     | `app/api/admin/get-excluded-ids/route.ts`| Get IDs to exclude from leads      |
| Admin Staff          | `app/api/admin/staff/route.ts`           | Admin staff management endpoint    |
| Admin Tasks          | `app/api/admin/tasks/route.ts`           | Admin task management endpoint     |
| Lookup User          | `app/api/lookup-user/route.ts`           | Look up user for auth override     |
| Staff Tasks          | `app/api/staff/tasks/route.ts`           | Staff CRM task management          |
| Create Sheet         | `app/api/staff/create-sheet/route.ts`    | Staff: Create new CRM sheet        |
| Delete Sheet         | `app/api/staff/delete-sheet/route.ts`    | Staff: Delete CRM sheet            |

### CRM Capabilities

The CRM system (`app/admin/crm`) provides:
- **Client Management**: Add, edit, delete client capabilities
- **Lead Tracking**: Track lead stage, type, source, and deal status
- **Communication**: Log comments and expected visit dates
- **Import/Export**: Bulk import via CSV and export functionality
- **Analytics Dashboard**: Visual analytics with charts (Recharts) for lead stages, types, and trends
- **Activity Logs**: Comprehensive audit trail of all CRM actions by staff


---

## Styling Guide

### Design System

The application uses a comprehensive design system defined in `app/globals.css` with CSS variables for consistent theming.

#### Color Palette

```css
:root {
  /* Theme is defined in app/globals.css */
  --primary: #f36a2a; /* Orange accent */
  --foreground: #1f1f1f; /* Dark text */
  --background: #fafafa; /* Page background */
  --surface: #ffffff; /* Cards/sections */
}
```

#### Typography

- **Headings + Body**: Poppins (configured via CSS variables in `app/globals.css`)

#### Spacing

Consistent spacing using Tailwind's spacing scale (4px base unit).

### Responsive Breakpoints

| Breakpoint | Minimum Width | Usage         |
| ---------- | ------------- | ------------- |
| `sm`       | 640px         | Small tablets |
| `md`       | 768px         | Tablets       |
| `lg`       | 1024px        | Small laptops |
| `xl`       | 1280px        | Desktops      |
| `2xl`      | 1536px        | Large screens |

---

## Authentication

### Overview

The application uses a multi-role authentication system:

1. **Admin Authentication** - Supabase Auth for admin users with separate `admins` table verification
2. **Staff Authentication** - Supabase Auth for staff users with `crm_staff` table verification
3. **User Authentication** - Supabase Auth (email/password) with user profile stored in `user_profiles`

Notes:

- User sign-in accepts **email or phone**. If a phone number is entered, the app looks up the associated email in `user_profiles`, then signs in via Supabase email/password.
- Admin sign-in uses a separate auth client (`supabaseAdmin`) and verifies against the `admins` table.
- Staff sign-in uses the `supabaseStaff` client and verifies against the `crm_staff` table.

### Admin Auth Context

The admin auth context (`lib/admin-auth.tsx`) provides admin authentication:

```typescript
import { useAdminAuth } from "@/lib/admin-auth";

function AdminComponent() {
  const { admin, loading, signIn, signOut } = useAdminAuth();

  if (loading) return <LoadingSpinner />;
  if (!admin) return <AdminLoginForm />;

  return <AdminDashboard admin={admin} />;
}
```

### User Auth Context

The user auth context (`lib/auth.tsx`) provides customer authentication:

```typescript
import { useAuth } from "@/lib/auth";

function MyComponent() {
  const { user, loading, signIn, signUp, signOut } = useAuth();

  if (loading) return <LoadingSpinner />;
  if (!user) return <LoginForm />;

  return <Dashboard user={user} />;
}
```

### Protected Routes

Admin routes are protected using the `AdminLayout` component which checks authentication status.

---

## Troubleshooting

### Common Issues

#### Images Not Loading

1. Verify Supabase Storage bucket is public
2. Check that image URLs are correctly formatted
3. Ensure storage policies allow public read access

#### Authentication Errors

1. Verify environment variables are set correctly
2. Check Supabase Auth settings
3. Ensure redirect URLs are configured

#### Database Queries Failing

1. Check RLS policies are correctly configured
2. Verify user has appropriate permissions
3. Check network connectivity to Supabase

#### Build Errors

1. Run `npm run lint` to check for errors
2. Ensure all dependencies are installed
3. Check TypeScript types are correct

### Getting Help

For additional support:

- Check the [Supabase Documentation](https://supabase.com/docs)
- Review [Next.js Documentation](https://nextjs.org/docs)
- Open an issue on GitHub

---

## Changelog

### v1.8.1 (June 2026)

- **Channel Partner Slab**: Added `cp_slab` field to properties for tracking CP commission slabs; surfaced in admin/staff property forms and detail pages.
- **CRM Activity Logs Date Filter**: Added from/to date range filter to `/admin/crm/logs`, filtering server-side on `created_at`.
- **Security Fixes**: Hardened RLS policies (see `supabase/migrations/20260624010000_security_fixes.sql`).

### v1.8.0 (June 2026)

- **Revenue Tracking**: New admin page (`/admin/revenue`) to log earnings and expenses with custom types and categories via native `<datalist>` combo inputs. Shows net profit summary stats.
- **Revenue Analytics**: Dedicated analytics page (`/admin/revenue/analytics`) with time-range filter (3m / 6m / 1y / all time), monthly earnings vs expenses bar chart, net profit trend line chart, and category breakdown pie charts (Recharts).
- **revenue_entries DB table**: New Supabase table with admin-only RLS. Type field accepts free-form text (no CHECK constraint) so admins can define custom entry types.

### v1.7.0 (April 2026)

- **CRM Tasks Enhancement**: Added comprehensive date filters and an overdue tasks tracking system for both Admins and Staff.
- **CRM Bulk Actions**: Re-introduced and optimized the **Bulk Update** feature for leads, allowing efficient management of multiple client stages and types.
- **CRM Client Flow**: Fixed the "View Client" task functionality by accurately redirecting to the CRM details page instead of an outdated modal.
- **Staff Lead Access**: Expanded staff permissions to include the ability to create new CRM leads. 
- **Property Additions**: Added `property_age` tracking for resale properties.
- **Call History**: Optimized and updated the calling history presentation.
- **CRM Sheet Attribution**: Added `crm_staff` references to CRM sheets for accurate creator tracking.

### v1.6.1 (April 2026)

- **CRM Audit & Ownership**: Enhanced caller info tracking in CRM (`addedById`, `addedByRole`) for precise comment attribution.
- **CRM Deletion Controls**: Staff can now explicitly delete individual CRM leads they added, and CRM sheets they created.

### v1.6.0 (April 2026)

- **Admin Site Visits**: Admins can now record their own site visits. Added `admin_id` to site visits tracking.
- **Client History in Site Visits**: Added `client_name` and `client_mobile` to site visits to track repeat visitors.
- **Task Assignment Enhancement**: Extended task assignment capabilities; tasks can now be assigned to any authorized user (Admins, Staff) using `auth.users`.
- **Inline Client Editing**: Added the ability for Staff/Admins to directly edit client details via client info modals straight from the task list.
- **CRM Simplification**: Completely removed the legacy bulk update feature in favor of individual record management to prevent accidental data overwrites.
- **Security Check & Cleanup**: Removed redundant/unused code, optimized endpoints, and secured API routes for improved performance and safety.

### v1.5.0 (March 2026)

- **Profile Pictures**: Added support for profile picture uploads for Admins and Staff.
- **Staff Sheet Creation**: Staff members can now be granted permission to create new CRM sheets.
- **CRM Enhancements**:
  - Added "Facing" preference to CRM leads.
  - Added "VDNB" (Video Done, Need Booking) stage to lead tracking.
  - Added "Added By" tracking for leads.
- **Task Management**:
  - Added time tracking to tasks and site visits.
  - Simplified task assignment (now using `auth.users` references).
  - Admins can now assign tasks to other admins or themselves.
- **Properties**: Added `rera_possession` tracking for RERA dates.
- **Storage**: Implemented RLS policies for `profile-pictures` bucket.
- **Security Check**: Removed bedrooms and bathrooms from CRM lead tracking.

### v1.4.0 (January 2026)
- Site Visits feature for staff (record visits with photo proof) and admin (view/filter all visits)
- Invoice history with `invoices` table and full JSONB data storage
- Granular staff permissions (`can_manage_properties`, `can_generate_invoices`)
- Staff-accessible Properties page (permission-gated)
- Staff-accessible Invoice Generator (permission-gated)
- Floor plan image support for properties
- Removed `bedrooms` and `bathrooms` columns from properties
- Changed `land_parcel` and `towers` columns to NUMERIC type
- `site-visit-photos` storage bucket for visit photo uploads
- CRM Analytics Dashboard with Recharts visualizations
- CRM Activity Logs viewer
- New components: `ConsultationFormModal`, `PriceRangeInput`, `PropertySectionNavbar`, `ReadMoreText`, `AdminCheckbox`
- `robots.ts` for dynamic robots.txt generation

- Recharts integration for Analytics Dashboard Visualizations
- Data export capabilities using `xlsx`

### v1.4.0 (January 2026)

### v1.3.1 (January 2026)

- Properties page search bar for user-friendly property searching
- Builder/Developer name field in property forms
- Min/Max price range fields for properties
- Video URLs support for property listings
- CRM UI improvements and bug fixes
- Secured API routes for staff management (authentication/authorization checks)
- Fixed input field icon overlap issues
- Staff Management moved to top-level admin section
- CRM data fetching improvements (removed 1000 record limit)

### v1.3.0 (January 2026)

- CRM System for managing clients and leads
- Vastu Consultation service page
- Interactive Onboarding Tour (Intro.js)
- Google Analytics integration
- Enhanced Security (Admins only display page access)
- Staff Management System (Create, Update, Delete Staff)
- Additional UI/UX refinements

### v1.2.0 (December 2024)

- Forgot Password / Reset Password functionality for users and admins
- Services pages (Home Loans, Interior Design)
- Rate limiting on API endpoints
- Security improvements with Content-Security-Policy headers
- Owner details collection for user property submissions
- Optional logging of signups/properties to Google Sheets

### v1.1.0 (December 2024)

- User property submission feature
- Admin property approvals panel
- User dashboard for tracking submitted properties
- State and city-based location filtering
- AI-powered property description generation (Google Gemini)
- Admin locations management page
- Enhanced responsive design across all pages
- Premium UI polish with improved animations and effects
- Lucide icons throughout the application

### v1.0.0 (December 2024)

- Property listing and details pages
- Real Estate Guide page with educational content
- Calculators page with EMI, Mortgage, and ROI calculators
- Admin dashboard with CRUD operations
- Contact form with inquiry management
- Supabase integration for database and storage
- Mobile-first responsive design with Tailwind CSS
- SEO optimized for all pages

---

## 👨‍💻 Developer

**Ashutosh Swamy**  
[![GitHub](https://img.shields.io/badge/GitHub-ashutoshswamy-181717?style=flat-square&logo=github)](https://github.com/ashutoshswamy)

---

<div align="center">
Made by <a href="https://github.com/ashutoshswamy">Ashutosh Swamy</a>
</div>
