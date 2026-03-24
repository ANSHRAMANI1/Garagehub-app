# Garage Hub Data Model

This schema is designed for the current Garage Hub Flutter project and fixes the mismatch between the existing codebase and the earlier feature checklist.

It separates:
- currently implemented entities
- entities that should be added next
- relationships between modules

## Overview

Recommended top-level collections:

1. `users`
2. `vehicles`
3. `job_cards`
4. `job_card_status_history`
5. `parts`
6. `vendors`
7. `stock_items`
8. `purchase_orders`
9. `estimations`
10. `invoices`
11. `notifications`
12. `payments`
13. `metrics_daily`
14. `dropdown_items`

## 1. users

Purpose:
- stores authentication-linked user records
- supports all app roles

Document ID:
- Firebase Auth UID

Fields:
- `uid: string`
- `role: string`
- `name: string`
- `email: string`
- `emailKey: string`
- `mobileNumber: string`
- `alternateMobileNumber: string`
- `address: string`
- `dateOfBirth: string`
- `gender: string`
- `bio: string`
- `photoUrl: string`
- `aadhaarCardPhotoUrl: string`
- `certificateUrls: list<string>`
- `bankName: string`
- `branchName: string`
- `accountNumber: string`
- `ifscCode: string`
- `workShift: string`
- `joiningDate: timestamp`
- `workExperience: string`
- `designation: string`
- `workType: string`
- `bloodGroup: string`
- `status: string`
- `notificationSettings: map`
- `verified: bool`
- `createdAt: timestamp`
- `updatedAt: timestamp`

Role values:
- `customer`
- `mechanic`
- `receptionist`
- `admin`
- `inventory_manager`

Notes:
- keep all people in one collection
- only fill role-specific fields when applicable

## 2. vehicles

Purpose:
- a customer can own multiple vehicles
- vehicle data should not be duplicated inside customer records

Document ID:
- auto ID

Fields:
- `vehicleId: string`
- `customerId: string`
- `vehicleNumber: string`
- `brandName: string`
- `vehicleType: string`
- `fuelType: string`
- `vehicleMake: string`
- `yearOfManufacture: string`
- `registrationNumber: string`
- `chassisNumber: string`
- `engineNumber: string`
- `color: string`
- `createdAt: timestamp`
- `updatedAt: timestamp`

Indexes:
- `customerId`
- `vehicleNumber`

## 3. job_cards

Purpose:
- main workshop transaction record

Document ID:
- auto ID

Fields:
- `jobCardId: string`
- `jobCardNumber: string`
- `customerId: string`
- `vehicleId: string`
- `createdBy: string`
- `assignedMechanicId: string`
- `assignedMechanicName: string`
- `serviceType: string`
- `customerComplaint: string`
- `workRequestedImageUrls: list<string>`
- `recommendedService: string`
- `recommendationReason: string`
- `laborCost: number`
- `partsCost: number`
- `status: string`
- `currentEstimationId: string`
- `invoiceId: string`
- `notes: list<map>`
- `createdAt: timestamp`
- `updatedAt: timestamp`

Embedded note shape:
- `note: string`
- `imagePath: string`
- `createdBy: string`
- `createdAt: timestamp`

Status values:
- `job_card_created`
- `diagnosis_started`
- `sent_for_approval`
- `estimate_approved`
- `estimation_declined`
- `work_in_progress`
- `testing`
- `completed`
- `delivered`

Notes:
- move customer and vehicle details out of this collection except where snapshotting is needed
- optional snapshot fields can be added later for reporting

## 4. job_card_status_history

Purpose:
- audit log of all status changes

Document ID:
- auto ID

Fields:
- `historyId: string`
- `jobCardId: string`
- `fromStatus: string`
- `toStatus: string`
- `changedBy: string`
- `remark: string`
- `createdAt: timestamp`

## 5. parts

Purpose:
- master catalog of serviceable parts

Document ID:
- auto ID

Fields:
- `partId: string`
- `partCode: string`
- `partName: string`
- `category: string`
- `manufacturerName: string`
- `brandName: string`
- `warranty: string`
- `unitPrice: number`
- `imageUrl: string`
- `preferredVendorId: string`
- `status: string`
- `createdAt: timestamp`
- `updatedAt: timestamp`

## 6. vendors

Purpose:
- vendor master records

Document ID:
- auto ID

Fields:
- `vendorId: string`
- `vendorName: string`
- `contactPersonName: string`
- `mobileNumber: string`
- `email: string`
- `address: string`
- `gender: string`
- `categoriesSupplied: list<string>`
- `status: string`
- `logoUrl: string`
- `createdAt: timestamp`
- `updatedAt: timestamp`

## 7. stock_items

Purpose:
- inventory ledger by part

Document ID:
- auto ID

Fields:
- `stockItemId: string`
- `partId: string`
- `partCode: string`
- `partName: string`
- `vendorId: string`
- `vendorName: string`
- `category: string`
- `manufacturerName: string`
- `stockQty: number`
- `reorderLevel: number`
- `unitPrice: number`
- `imageUrl: string`
- `lastPurchaseDate: timestamp`
- `status: string`
- `createdAt: timestamp`
- `updatedAt: timestamp`

Suggested status values:
- `in_stock`
- `low_stock`
- `out_of_stock`

## 8. purchase_orders

Purpose:
- procurement records

Document ID:
- auto ID

Fields:
- `purchaseOrderId: string`
- `purchaseNumber: string`
- `vendorId: string`
- `vendorName: string`
- `purchaseDate: timestamp`
- `status: string`
- `items: list<map>`
- `subTotal: number`
- `taxAmount: number`
- `totalAmount: number`
- `createdBy: string`
- `createdAt: timestamp`
- `updatedAt: timestamp`

PO item shape:
- `partId: string`
- `partName: string`
- `manufacturerName: string`
- `quantity: number`
- `unitPrice: number`
- `amount: number`

Status values:
- `draft`
- `ordered`
- `received`
- `cancelled`

## 9. estimations

Purpose:
- customer approval estimate linked to a job card

Document ID:
- auto ID

Fields:
- `estimationId: string`
- `jobCardId: string`
- `customerId: string`
- `vehicleId: string`
- `laborCost: number`
- `partsCost: number`
- `discount: number`
- `taxPercent: number`
- `subTotal: number`
- `taxAmount: number`
- `totalAmount: number`
- `status: string`
- `dueDate: timestamp`
- `createdBy: string`
- `approvedByCustomer: bool`
- `approvedAt: timestamp`
- `rejectedReason: string`
- `items: list<map>`
- `createdAt: timestamp`
- `updatedAt: timestamp`

Estimation item shape:
- `partId: string`
- `partName: string`
- `partCode: string`
- `quantity: number`
- `unitPrice: number`
- `amount: number`

Status values:
- `draft`
- `sent`
- `approved`
- `rejected`
- `expired`

## 10. invoices

Purpose:
- final billing document after approval/completion

Document ID:
- auto ID

Fields:
- `invoiceId: string`
- `invoiceNumber: string`
- `jobCardId: string`
- `estimationId: string`
- `customerId: string`
- `vehicleId: string`
- `customerName: string`
- `vehicleNumber: string`
- `paymentStatus: string`
- `paymentMode: string`
- `currency: string`
- `subTotal: number`
- `discount: number`
- `taxAmount: number`
- `total: number`
- `amountPaid: number`
- `amountDue: number`
- `invoiceDate: timestamp`
- `dueDate: timestamp`
- `items: list<map>`
- `createdBy: string`
- `createdAt: timestamp`
- `updatedAt: timestamp`

Invoice item shape:
- `itemName: string`
- `qty: number`
- `unitPrice: number`
- `amount: number`

Payment status values:
- `unpaid`
- `partial`
- `paid`
- `overdue`

Payment mode values:
- `cash`
- `online`
- `card`
- `upi`
- `bank_transfer`

## 11. notifications

Purpose:
- app notifications for all roles

Document ID:
- auto ID

Fields:
- `notificationId: string`
- `senderId: string`
- `receiverId: string`
- `title: string`
- `body: string`
- `type: string`
- `referenceId: string`
- `referenceType: string`
- `isRead: bool`
- `createdAt: timestamp`

Examples:
- new job card
- estimate approval request
- estimate approved
- low stock alert
- invoice generated

## 12. payments

Purpose:
- actual payment transactions against invoices

Document ID:
- auto ID

Fields:
- `paymentId: string`
- `invoiceId: string`
- `customerId: string`
- `amount: number`
- `paymentMode: string`
- `paymentStatus: string`
- `transactionReference: string`
- `paidAt: timestamp`
- `receivedBy: string`
- `remark: string`
- `createdAt: timestamp`

## 13. metrics_daily

Purpose:
- pre-aggregated dashboard reporting

Document ID:
- `YYYY-MM-DD`

Fields:
- `date: string`
- `totalCreatedJobs: number`
- `totalCompletedJobs: number`
- `totalPendingJobs: number`
- `totalEarning: number`
- `totalIncome: number`
- `totalExpense: number`
- `newCustomers: number`
- `lowStockItems: number`
- `createdAt: timestamp`
- `updatedAt: timestamp`

Notes:
- this is derived data
- update from Cloud Functions, cron, or backend jobs

## 14. dropdown_items

Purpose:
- central source for configurable dropdown values

Document ID:
- auto ID

Fields:
- `dropdownItemId: string`
- `group: string`
- `label: string`
- `value: string`
- `sortOrder: number`
- `isActive: bool`
- `metadata: map`
- `createdAt: timestamp`
- `updatedAt: timestamp`

Suggested groups:
- `part_category`
- `vehicle_type`
- `fuel_type`
- `service_type`
- `payment_mode`
- `gender`
- `role`
- `vendor_category`

## Relationships

- one `user(customer)` -> many `vehicles`
- one `vehicle` -> many `job_cards`
- one `job_card` -> many `job_card_status_history`
- one `job_card` -> zero or many `estimations`
- one `job_card` -> zero or one `invoice`
- one `vendor` -> many `parts`
- one `part` -> one or many `stock_items`
- one `purchase_order` -> many PO items
- one `invoice` -> many `payments`
- one `user` -> many `notifications`

## What Matches The Current Code

Already close to current implementation:
- `users`
- `job_cards`

Present in UI but not really persisted yet:
- `estimations`
- `parts`
- `vendors`
- `purchase_orders`
- `notifications`
- `payments`
- `metrics_daily`

Missing and should be added:
- `vehicles`
- `invoices`
- `dropdown_items`
- `job_card_status_history`

## Migration Guidance For This Project

Recommended order:

1. Keep `users` as the main auth-linked collection.
2. Add `vehicles` and stop storing only a single vehicle on the customer profile.
3. Refactor `job_cards` to reference `customerId` and `vehicleId`.
4. Move receptionist demo inventory data into `vendors`, `parts`, `stock_items`, and `purchase_orders`.
5. Persist `estimations` instead of keeping them only in controller memory.
6. Add `invoices` and `payments`.
7. Replace hardcoded notifications with the `notifications` collection.
8. Add `metrics_daily` and `dropdown_items` last.

## Minimal Version If You Want To Ship Faster

If you want a smaller first production schema, start with:

1. `users`
2. `vehicles`
3. `job_cards`
4. `vendors`
5. `parts`
6. `stock_items`
7. `purchase_orders`
8. `estimations`
9. `invoices`
10. `notifications`

That is enough for the current app flows without overbuilding analytics on day one.
