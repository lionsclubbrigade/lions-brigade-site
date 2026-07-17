# Lions Club Brigade — Website Setup Guide (v2)

Plain HTML/CSS/JS — no build tools. Two free services power the "smart"
parts: **Supabase** (database + logins) and **Formspree** (volunteer form
email). Donations go via **direct bank transfer / UPI QR code** — no
payment gateway needed. Hosting is free on **Vercel**.

Total monthly cost: **₹0**. You already own the domain.

**What's new in this version:** admin-approval workflow for blog posts,
DPDP 2023-aligned privacy policy, a public Transparency page, a Board of
Members page, a public Events calendar, rotating "wisdom" quotes, a
donation progress bar, preset donation amounts, and tighter database
security (see "Security notes" at the bottom).

---

## Step 1 — Create your free Supabase project

1. https://supabase.com → sign up free → New Project
2. Pick a region close to India (Singapore is usually fastest)
3. Save your database password somewhere safe

## Step 2 — Create the database tables

1. Supabase → **SQL Editor** → New Query
2. Paste in all of `supabase-schema.sql` from this folder → **Run**

This creates: `posts`, `members`, `events`, `club_notes`, `board_members`,
`wisdom_quotes`, and `donation_progress` — plus the security rules for each.

## Step 3 — Connect the site to your project

1. Supabase → **Project Settings → API**
2. Copy the **Project URL** and **anon public** key into `config.js`

## Step 4 — Make yourself the admin

1. Go to `write.html` or `members.html` on your local site and sign up
   once with your own email (or add yourself via Supabase → Authentication
   → Users → Add User)
2. Supabase → **Table Editor → members** → add a row: your `user_id`
   (copy from Authentication tab), your name, and set **is_admin = true**

Now you can log into `admin.html` to approve blog posts.

## Step 5 — Add blog writers

Supabase → Authentication → Users → Add User (tick "Auto Confirm User").
Share the email + temporary password. They log in at `write.html`,
submit an entry, and it goes into your queue at `admin.html` — nothing
appears on the public Field Log until you approve it there.

## Step 6 — Add members (birthdays, meetings)

Same as Step 5 for their login. Then Supabase → Table Editor → **members**
→ add their name and birthday. Add meetings/events in **Table Editor →
events** — tick `is_public` for anything you want visible on the public
Events page; leave it unticked for internal-only meetings.

## Step 7 — Add your board members

Supabase → Table Editor → **board_members** → add each person's name,
role, a short bio, and (optionally) a photo URL. If you don't have photo
hosting yet, leave `photo_url` blank — the site shows their initials
instead until you add one.

## Step 8 — Edit the wisdom quotes and donation goal

- **Quotes:** Table Editor → `wisdom_quotes` → add/edit/delete rows anytime,
  no code changes needed — they rotate automatically on the homepage.
- **Donation goal:** Table Editor → `donation_progress` → update
  `raised_amount` as donations come in (manually, since this is a
  no-backend setup) to keep the homepage progress bar current.

## Step 9 — Set up the volunteer form (Formspree)

1. https://formspree.io → sign up free → New Form
2. Copy the endpoint (`https://formspree.io/f/xxxxxxx`)
3. In `index.html`, find `FORMSPREE_ENDPOINT` near the bottom, paste it in

## Step 10 — Set up donations (Bank Transfer + UPI QR)

No payment gateway, no fees, no KYC approval wait — just your bank's own
UPI QR code and account details.

1. Open your bank's app (or GPay/PhonePe "Business"/"Collect" mode) and
   generate a UPI QR code for your account — most banking apps have this
   under "Receive money" or "My QR code." Save it as an image.
2. Rename that image `upi-qr.png` and place it in this same folder,
   alongside `index.html`. It'll appear automatically in the donate
   section — no code editing needed for the QR itself.
3. Open `index.html` in a text editor, find `[your-club-upi-id]@upi`
   near the "Scan to Pay" section, and replace it with your real UPI ID
   (e.g. `lionsbrigade@oksbi`) so people can also type it in manually.
4. Find the bank details table (`[Account Name]`, `[Account Number]`,
   `[IFSC Code]`, `[Bank, Branch]`) in the same section and replace each
   placeholder with your real details. Save.

*How it works:* a UPI QR code is just an image encoding your UPI ID —
any UPI app (GPay, PhonePe, Paytm, BHIM, Amazon Pay) can scan it and
pre-fill the payment straight to your account. There's no processing fee
and no company sitting between the donor and your bank account.

If you'd like a fresh QR code generated directly from your UPI ID instead
of pulling one from your banking app, share the UPI ID and it can be
generated as a ready-to-use image.

## Step 11 — Fill in your Privacy Policy and Transparency page

- `privacy-policy.html` — replace the `[bracketed placeholders]` with your
  actual Grievance Officer name, email, and registered address. This is a
  starting template, not legal advice — have it checked by someone
  familiar with the DPDP Act, 2023.
- `transparency.html` — add your real registration numbers (80G, 12A,
  NGO Darpan, Lions District) and fund-utilization percentages once you
  have them.

## Step 12 — Deploy the site

1. Create a GitHub repo, upload every file in this folder (including
   `vercel.json` — it adds free security headers automatically)
2. https://vercel.com → sign up with GitHub → Add New Project → Deploy
3. Vercel → your project → **Settings → Domains** → add your domain →
   add the DNS records it shows you at your domain registrar

---

## Security notes (in plain terms)

- **Approval workflow:** writers can never publish directly — every new
  post is forced into a `pending` state at the database level, not just
  in the page's design. Only an admin account can move it to `published`.
- **Row Level Security (RLS):** every table has rules baked in at the
  database itself, so even if someone tampers with the website's code in
  their browser, they still can't read or write data they're not allowed to.
- **XSS protection:** any text that members or writers submit (post
  bodies, names, etc.) is safely escaped before being shown on the page,
  so it can never be used to inject malicious code into the site.
- **Security headers:** `vercel.json` adds standard browser protections
  (clickjacking prevention, content-type sniffing prevention, a content
  security policy) automatically on every deploy — no ongoing work needed.
- **Payments:** donations happen entirely inside the donor's own banking
  or UPI app — your site never collects, transmits, or stores any payment
  detail, card number, or bank credential.
- **Passwords:** handled entirely by Supabase's auth system, stored
  securely hashed — you and your code never see them in plain text.

## What to try next, in order

1. Approve your first blog post at `admin.html`
2. Add your board members and check `board.html`
3. Add one public event and confirm it shows on `events.html`
4. Update the donation goal numbers as real donations come in
