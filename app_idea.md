# EchoWhisper - Application Overview

## General Concept

EchoWhisper is a **free, independent mobile social media app**.  
It does not require manual account registration. Once installed, it automatically generates an account by combining the device ID with the date.  

Users can:

- Select an avatar image from predefined options.  
- Set any display name (up to 40 characters).  
- Change the display name anytime.  

The app is **text-only** based (no media uploads), similar to Facebook but simplified.

---

## Core Features

### Posting & Interaction

- Users can create text-only posts.
- Others can react with emojis or write comments.
- Unwanted or disturbing posts can be reported.
  - If a post is reported **more than 10 times**, it is automatically deleted.
- Users can block other users, hiding all of their posts.

### Navigation

- **Home**: View others’ posts and create new posts.  
- **Notifications**:  
  - Notified when someone reacts/comments on your post.  
  - Notified when someone comments on a post you also commented on.  
- **Menu**: Access Profile, Settings, About.

### Profile

- Select/change profile picture (avatar).  
- Edit display name (within 40 characters).  
- View all posts they have created.
- Each post in the profile includes a menu with a **Delete** option.
- Tap on post author name/date to navigate to their profile (reuses existing Profile Screen).

### Settings

- Change app color theme.  
- Change app language: **English, Japanese, Burmese**.

### About

- Displays app name, version, developer, and repositories used.

---

## Technology Stack

- **Frontend (Mobile App):** Flutter  
- **Backend (API):** Spring Framework  
- **Notifications:** Firebase Cloud Messaging  

---

## Merged Points (Duplicates)

- Automatic account creation via device ID + date (instead of manual sign-up).  
- Avatar selection instead of personal image upload.  
- Text-only content focus.  
- Post interaction through emojis and comments.  

---

## Unique Features

- Automatic deletion of posts after **10+ reports**.  
- Multi-language support (**English, Japanese, Burmese**).  
- Ability to change display name anytime.  
- No traditional account registration required.  
- Profile strictly limited to avatar + name (no personal details).  
