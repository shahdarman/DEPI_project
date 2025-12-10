# 📱 Collaboration List

[cite_start]**Collaboration List** is a mobile app that empowers users to create and share task, idea, shopping, or any list-based content with others in real-time[cite: 11].

> [cite_start]*"Every list starts with an idea... and every great idea needs a team that works together."* [cite: 239]

## 📖 Overview
[cite_start]The goal of this project is to transform everyday lists from solo tools into smart collaborative hubs used for work, study, family, and social planning[cite: 13]. [cite_start]Unlike traditional lists or solo apps, this application combines simplicity with real-time collaboration, allowing multiple users to edit simultaneously[cite: 19, 20].

## ✨ Key Features (MVP)
* [cite_start]**Instant Creation:** Create lists in seconds with text, images, links, and due dates[cite: 25].
* [cite_start]**Real-Time Sync:** Synchronizes data instantly across all devices, similar to Google Docs for lists[cite: 31].
* [cite_start]**Invite-Only Sharing:** Owners send invites via email; once accepted, collaborators can freely edit and add items[cite: 26, 27].
* [cite_start]**Owner Control:** The list owner has full authentication control and can remove any participant at any time[cite: 28, 30].
* [cite_start]**Task Assignment:** Assign specific tasks to users using mentions (@username)[cite: 32].
* [cite_start]**Smart Notifications:** Alerts users only when mentioned or when a deadline approaches[cite: 33].
* [cite_start]**Offline Mode:** Works offline and syncs automatically when back online[cite: 34].
* [cite_start]**Auto-Cleanup:** When the owner marks a list as "complete," it is permanently deleted for everyone to keep the app organized[cite: 35, 37].

## 🛠️ Tech Stack
[cite_start]This project is executed entirely by a team of software engineers specialized in the **Flutter** framework[cite: 233].

* [cite_start]**Framework:** Flutter (Cross-platform implementation)[cite: 234].
* [cite_start]**Language:** Dart[cite: 234].
* [cite_start]**Platforms:** iOS & Android[cite: 227].

## 🗄️ Database Design
[cite_start]The database schema is designed to support real-time collaboration with five primary tables[cite: 49]:

1.  [cite_start]**Users:** Central table for account information[cite: 50].
2.  [cite_start]**ShoppingLists:** Stores individual lists linked to an owner[cite: 51].
3.  [cite_start]**Items:** Stores individual items within each list[cite: 52].
4.  [cite_start]**Invitations:** A temporary log for managing pending invites[cite: 53].
5.  [cite_start]**ListCollaborators:** A junction table handling the Many-to-Many relationship between users and shared lists[cite: 54, 80].

## 🎨 UI/UX Design
[cite_start]The interface is designed to be **Clean, Intuitive, and Efficient**[cite: 154]. [cite_start]It prioritizes clarity and immediate feedback for every user action[cite: 165].

* [cite_start][**View Figma Design**](https://www.figma.com/design/92JtBgw7DyLdXdP0aMqsNv/Shahd?node-id=0-1&p=f&t=GecFW5yk3DQpCU1j-0) [cite: 219]

## 🚀 Future Work
* [cite_start]**Voting System:** Allow users to vote on items (e.g., choosing a restaurant)[cite: 39].
* [cite_start]**AI Suggestions:** Auto-suggest ready-made lists based on keywords (e.g., "dinner")[cite: 40].
* [cite_start]**Templates:** Pre-made lists for events like weddings or trips[cite: 41].
* [cite_start]**Gamification:** Points, badges, and leaderboards[cite: 43].

## 📥 Getting Started

To clone and run this application, you'll need [Git](https://git-scm.com) and [Flutter](https://flutter.dev/docs/get-started/install) installed on your computer.

```bash
# Clone the repository
git clone [https://github.com/shahdarman/DEPI_project.git](https://github.com/shahdarman/DEPI_project.git)

# Navigate to the directory
cd DEPI_project

# Install dependencies
flutter pub get

# Run the app
flutter run
