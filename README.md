# AI-Powered Campus Lost and Found Management System

An AI-powered campus Lost and Found platform designed to streamline item recovery through intelligent matching, secure claim verification, and centralized item management.

This system replaces traditional manual Lost and Found announcements with an integrated platform that connects students, campus security officers, and administrators.

> **Academic Group Project**  
> This project was collaboratively developed by a team. The individual contributions listed below identify the components I personally worked on, rather than claiming ownership of the entire application.

## Overview

The platform enables students to report lost belongings, submit found-item information, and receive relevant match notifications. It incorporates AI-based matching to identify potentially related lost and found items while supporting a secure verification process before items are returned.

The application consists of three main components:

- **Frontend:** A React-based user interface for students, security officers, and administrators.
- **Backend:** A Spring Boot REST API responsible for application logic, authentication, and data management.
- **AI Service:** A Python FastAPI service supporting embedding generation and AI-powered item matching.

## Key Features

- **Lost Item Reporting** – Submit lost-item reports with descriptions and relevant information.
- **Found Item Reporting** – Register found belongings and provide item details.
- **AI-Powered Item Matching** – Use embedding-based representations and vector similarity techniques to identify potential matches.
- **User Dashboard** – Access a centralized interface for managing and monitoring user-related activities.
- **Secure Claim Verification** – Support a structured claim process involving campus security.
- **Role-Based Access Control** – Provide separate access and functionality for students, security officers, and administrators.
- **Notifications** – Notify relevant users about potential matches and application updates.
- **Administrative Management** – Support system administration and activity monitoring.

## My Contributions

**Dias W.K.H.K. (IT24100422)**

As a member of the project team, I was responsible for the embedding-related components and the user dashboard.

My contributions included:

- **Embedding Components:** Development of the embedding-related functionality used to represent item information for AI-powered matching.
- **Embedding Integration:** Work on the embedding components and their integration within the application's item-matching workflow.
- **User Dashboard:** Design and development of the student-facing dashboard and its associated user interface components.
- **Frontend Functionality:** Implementation of the user-facing dashboard components and related interactions.

*The remaining application components were developed collaboratively by other team members.*

## Technology Stack

| Category | Technologies |
|---|---|
| Frontend | React, Vite, JavaScript, CSS |
| Backend | Java, Spring Boot |
| AI Service | Python, FastAPI |
| Machine Learning | CLIP, scikit-learn |
| Embeddings & Retrieval | Text/Image Embeddings, PostgreSQL, pgvector |
| Database | PostgreSQL |
| Authentication | JWT |
| Image Storage | Cloudinary |
| Containerization | Docker, Docker Compose |
| Version Control | Git, GitHub |

## System Architecture

The application follows a multi-service architecture:

```text
             Student / Security / Admin
                        |
                        v
               React + Vite Frontend
                        |
                        v
              Spring Boot REST API
                  /          \
                 v            v
          PostgreSQL       FastAPI AI Service
          + pgvector              |
                                  v
                         Embedding Generation
                                  |
                                  v
                         Vector Retrieval
                                  |
                                  v
                         Matching Pipeline
```

The backend coordinates application operations, while the AI service supports embedding generation and item-matching functionality.

## Project Structure

```text
Lost_n_Found/
│
├── frontend/              # React + Vite application
│   ├── src/
│   │   ├── components/
│   │   ├── pages/
│   │   ├── services/
│   │   ├── context/
│   │   ├── hooks/
│   │   └── router/
│   └── package.json
│
├── backend/               # Spring Boot REST API
│   ├── src/
│   │   ├── main/
│   │   └── test/
│   └── pom.xml
│
├── ai-service/            # Python FastAPI AI service
│   ├── app/
│   ├── scripts/
│   ├── tests/
│   └── requirements.txt
│
├── docker-compose.yml
├── architecture.md
├── api-contract.md
└── README.md
```

## Getting Started

### Prerequisites

- Node.js and npm
- Java Development Kit (JDK)
- Python
- PostgreSQL with the pgvector extension
- Docker Desktop (for containerized execution)

### 1. Clone the Repository

```bash
git clone https://github.com/IT24100422/Lost_n_Found.git
cd Lost_n_Found
```

### 2. Configure Environment Variables

Review the `.env.example` files provided in the respective service directories and configure the required environment variables.

Do not commit actual credentials, API keys, or secret values.

### 3. Run with Docker Compose

From the project root directory:

```bash
docker compose up --build
```

### 4. Run Services Individually

**Frontend**

```bash
cd frontend
npm install
npm run dev
```

**Backend**

```bash
cd backend
./mvnw spring-boot:run
```

On Windows PowerShell, use:

```powershell
.\mvnw.cmd spring-boot:run
```

**AI Service**

```bash
cd ai-service
pip install -r requirements.txt
uvicorn app.main:app --reload
```

Ensure PostgreSQL, pgvector, and the required environment variables are configured before starting the services.

## Service Endpoints

| Service | Local Address |
|---|---|
| Frontend | http://localhost:3000 |
| Backend API | http://localhost:8080 |
| AI Service | http://localhost:8000 |
| PostgreSQL | localhost:5432 |

## Documentation

- `architecture.md` – System architecture and technical design.
- `api-contract.md` – API specifications and service communication.
- `.env.example` files – Environment configuration templates.

## Academic Project

Developed collaboratively as a university group project, with individual responsibilities distributed across frontend development, backend engineering, and AI/ML components.

**Repository:** https://github.com/IT24100422/Lost_n_Found
