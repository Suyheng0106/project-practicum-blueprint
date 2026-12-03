import { PrismaClient, Role, EmploymentType, WorkExperienceType, JobStatus, ApplicationStatus } from '@prisma/client';
import bcrypt from 'bcrypt';

const prisma = new PrismaClient();

async function main() {
  console.log('Seeding database with clean initial data...');

  // Clear existing data in reverse dependency order
  await prisma.preparationGuideSkill.deleteMany();
  await prisma.preparationGuide.deleteMany();
  await prisma.savedJob.deleteMany();
  await prisma.jobApplication.deleteMany();
  await prisma.jobRequiredSkill.deleteMany();
  await prisma.jobListing.deleteMany();
  await prisma.company.deleteMany();
  await prisma.candidateSkill.deleteMany();
  await prisma.candidateAchievement.deleteMany();
  await prisma.candidateExperience.deleteMany();
  await prisma.candidateProject.deleteMany();
  await prisma.candidateProfile.deleteMany();
  await prisma.skill.deleteMany();
  await prisma.category.deleteMany();
  await prisma.user.deleteMany();

  const passwordHash = await bcrypt.hash('Password123!', 10);

  // 1. Seed Standardized Categories Lookup Table
  console.log('Seeding standardized categories...');
  const categoryNames = [
    'Mobile Development',
    'Frontend',
    'Backend',
    'Database',
    'DevOps & Cloud',
    'QA & Testing',
    'Software Engineering',
    'Portfolio Guides',
    'Interview Tips',
  ];

  const categoryMap = new Map<string, string>();
  for (const name of categoryNames) {
    const created = await prisma.category.create({ data: { name } });
    categoryMap.set(name, created.id);
  }

  const getCategoryId = (name: string): string => {
    const id = categoryMap.get(name);
    if (!id) throw new Error(`Missing seeded category: ${name}`);
    return id;
  };

  // 2. Seed Skills Catalog
  console.log('Seeding technical skills taxonomy...');
  const skillData = [
    { name: 'Flutter', category: 'Mobile Development' },
    { name: 'React Native', category: 'Mobile Development' },
    { name: 'Swift', category: 'Mobile Development' },
    { name: 'Kotlin', category: 'Mobile Development' },
    { name: 'TypeScript', category: 'Frontend' },
    { name: 'React', category: 'Frontend' },
    { name: 'Next.js', category: 'Frontend' },
    { name: 'HTML/CSS', category: 'Frontend' },
    { name: 'Node.js', category: 'Backend' },
    { name: 'Express', category: 'Backend' },
    { name: 'Python', category: 'Backend' },
    { name: 'FastAPI', category: 'Backend' },
    { name: 'PostgreSQL', category: 'Database' },
    { name: 'MongoDB', category: 'Database' },
    { name: 'Git', category: 'Software Engineering' },
    { name: 'Docker', category: 'DevOps & Cloud' },
    { name: 'Linux', category: 'DevOps & Cloud' },
    { name: 'Jest', category: 'QA & Testing' },
  ];

  const skillMap = new Map<string, string>();
  for (const s of skillData) {
    const created = await prisma.skill.create({
      data: {
        name: s.name,
        categoryId: getCategoryId(s.category),
      },
    });
    skillMap.set(s.name, created.id);
  }

  // 2. Seed Users
  console.log('Seeding demo accounts...');
  // Candidate: Sokha
  const candidateUser = await prisma.user.create({
    data: {
      email: 'sokha.pech@it.edu.kh',
      passwordHash,
      role: Role.CANDIDATE,
    },
  });

  // Employer: Dara
  const employerUser = await prisma.user.create({
    data: {
      email: 'dara.recruiter@techbridge.kh',
      passwordHash,
      role: Role.EMPLOYER,
    },
  });

  // 3. Seed Candidate Profile (Sokha)
  console.log('Seeding Sokha candidate profile...');
  const candidateProfile = await prisma.candidateProfile.create({
    data: {
      userId: candidateUser.id,
      fullName: 'Sokha Pech',
      bio: 'IT candidate passionate about Flutter and backend engineering.',
      university: 'Royal University of Phnom Penh',
      major: 'Computer Science',
      yearOfStudy: 3,
      portfolioUrl: 'https://github.com/sokhapech',
    },
  });

  // Candidate Skills: Flutter, Git, TypeScript
  const sokhaSkills = ['Flutter', 'Git', 'TypeScript'];
  for (const skillName of sokhaSkills) {
    const skillId = skillMap.get(skillName);
    if (skillId) {
      await prisma.candidateSkill.create({
        data: {
          candidateProfileId: candidateProfile.id,
          skillId,
        },
      });
    }
  }

  // Candidate Project
  await prisma.candidateProject.create({
    data: {
      candidateProfileId: candidateProfile.id,
      title: 'E-Commerce Mobile App',
      description: 'Candidate group capstone project built with Flutter and REST APIs.',
      projectUrl: 'https://github.com/sokhapech/shop',
    },
  });

  // Candidate Experience
  await prisma.candidateExperience.create({
    data: {
      candidateProfileId: candidateProfile.id,
      title: 'Junior Web Developer Intern',
      companyName: 'TechStart Solutions',
      employmentType: WorkExperienceType.INTERNSHIP,
      location: 'Phnom Penh',
      isCurrent: false,
      startDate: new Date('2025-06-01'),
      endDate: new Date('2025-09-01'),
      description: 'Assisted in building responsive frontend modules with React and TypeScript.',
    },
  });

  // Candidate Achievement
  await prisma.candidateAchievement.create({
    data: {
      candidateProfileId: candidateProfile.id,
      title: '1st Place - University Hackathon',
      issuer: 'RUPP Tech Fair',
      issueDate: new Date('2025-10-15'),
      description: 'Built an automated student portal in 24 hours.',
      certificateUrl: 'https://certificates.example.com/ach001',
    },
  });

  // 4. Seed Employer Company (TechBridge Solutions)
  console.log('Seeding company and job listings...');
  const company = await prisma.company.create({
    data: {
      userId: employerUser.id,
      name: 'TechBridge Solutions',
      industry: 'Software Development',
      location: 'Phnom Penh, Cambodia',
      website: 'https://techbridge.kh',
      description: 'Leading tech company providing digital and software solutions.',
      logoUrl: 'https://via.placeholder.com/150',
    },
  });

  // Job Listing 1: Junior Flutter Developer Intern (Required: Flutter, Git, Docker)
  // Note: Sokha matches Flutter & Git (2/3 = 67%), missing Docker (skill gap!)
  const job1 = await prisma.jobListing.create({
    data: {
      companyId: company.id,
      title: 'Junior Flutter Developer Intern',
      description: 'Great internship opportunity for IT candidates to build mobile apps in Flutter. You will collaborate with senior engineers to deliver user interfaces and consume REST APIs.',
      categoryId: getCategoryId('Mobile Development'),
      employmentType: EmploymentType.INTERNSHIP,
      location: 'Phnom Penh',
      isRemote: false,
      stipendAmountCents: 25000, // $250.00 / month
      status: JobStatus.OPEN,
    },
  });

  for (const sName of ['Flutter', 'Git', 'Docker']) {
    const sId = skillMap.get(sName);
    if (sId) {
      await prisma.jobRequiredSkill.create({
        data: {
          jobListingId: job1.id,
          skillId: sId,
        },
      });
    }
  }

  // Job Listing 2: Junior Backend Developer (Required: Node.js, TypeScript, PostgreSQL, Docker)
  const job2 = await prisma.jobListing.create({
    data: {
      companyId: company.id,
      title: 'Junior Backend Developer',
      description: 'Seeking an enthusiastic entry-level backend engineer with TypeScript and Node.js knowledge. You will build and optimize database queries and RESTful services.',
      categoryId: getCategoryId('Backend'),
      employmentType: EmploymentType.ENTRY_LEVEL,
      location: 'Phnom Penh',
      isRemote: true,
      stipendAmountCents: 35000, // $350.00 / month
      status: JobStatus.OPEN,
    },
  });

  for (const sName of ['Node.js', 'TypeScript', 'PostgreSQL', 'Docker']) {
    const sId = skillMap.get(sName);
    if (sId) {
      await prisma.jobRequiredSkill.create({
        data: {
          jobListingId: job2.id,
          skillId: sId,
        },
      });
    }
  }

  // Job Listing 3: Frontend Developer Intern (Required: TypeScript, React, HTML/CSS, Git)
  const job3 = await prisma.jobListing.create({
    data: {
      companyId: company.id,
      title: 'Frontend Developer Intern',
      description: 'Join our web team to create responsive interfaces using modern React and TypeScript. Perfect for IT students looking to apply their frontend skills.',
      categoryId: getCategoryId('Frontend'),
      employmentType: EmploymentType.INTERNSHIP,
      location: 'Phnom Penh',
      isRemote: false,
      stipendAmountCents: 20000, // $200.00 / month
      status: JobStatus.OPEN,
    },
  });

  for (const sName of ['TypeScript', 'React', 'HTML/CSS', 'Git']) {
    const sId = skillMap.get(sName);
    if (sId) {
      await prisma.jobRequiredSkill.create({
        data: {
          jobListingId: job3.id,
          skillId: sId,
        },
      });
    }
  }

  // 5. Seed Preparation Guides with Many-to-Many Skill Links
  console.log('Seeding preparation guides and guide skills...');
  const guidesData = [
    {
      title: 'Docker Essentials for Junior Backend Roles',
      category: 'DevOps & Cloud',
      summary: 'Step-by-step introduction to Docker containers, images, and docker-compose for junior developers.',
      content: '## Docker Essentials\nContainers isolate application dependencies from host systems. When building microservices or APIs with Node.js and PostgreSQL, Docker guarantees consistent runtime environments across local development and production.\n\n### Key Concepts\n- **Dockerfile**: Blueprint for your image.\n- **Image**: Immutable snapshot of your app.\n- **Container**: Running instance of an image.\n- **docker-compose**: Tool for defining multi-container applications.',
      skills: ['Docker'],
    },
    {
      title: 'Structuring a Clean Architecture Flutter App',
      category: 'Mobile Development',
      summary: 'Learn how to organize Flutter folders, models, controllers, and services for production-grade apps.',
      content: '## Clean Architecture in Flutter\nOrganizing code into domain, data, and presentation layers prevents spaghetti code. Keep business logic outside of UI widgets using providers or Bloc patterns.\n\n### Folder Guidelines\n- `core/`: Constants, themes, and network clients.\n- `features/`: Module-based folders containing presentation and data layers.\n- `shared/`: Reusable widgets and UI elements.',
      skills: ['Flutter', 'Git'],
    },
    {
      title: 'Git Branching & Pull Request Etiquette',
      category: 'Portfolio Guides',
      summary: 'How to maintain clean git commits, write PR descriptions, and collaborate on tech teams.',
      content: '## Collaborative Git Workflows\nEmployers value candidates who write atomic commits and understandable pull requests.\n\n### Best Practices\n1. Follow conventional commit messages (`feat:`, `fix:`, `refactor:`).\n2. Create feature branches from `main` or `develop`.\n3. Always rebase or pull before submitting a pull request to resolve conflicts early.',
      skills: ['Git'],
    },
    {
      title: 'Modern TypeScript Patterns for Junior Devs',
      category: 'Frontend',
      summary: 'Essential TypeScript features: interfaces, types, generics, and strict null checks explained simply.',
      content: '## Writing Safe TypeScript\nTypeScript adds static typing to JavaScript, catching type mismatches at compile time rather than runtime.\n\n### Key Patterns\n- Favor `interface` for public API contracts and object shapes.\n- Use `type` for unions and primitives.\n- Enable `strict: true` in `tsconfig.json` for maximum type safety.',
      skills: ['TypeScript'],
    },
    {
      title: 'How to Structure an IT Internship Portfolio',
      category: 'Portfolio Guides',
      summary: 'Step-by-step tips for candidates showcasing coding projects and GitHub repositories to employers.',
      content: '## Building Your First Portfolio\nWhen applying for your first software job, recruiters look for evidence of problem solving.\n\n1. Host at least two polished, working projects with live demo links.\n2. Write clear README files with setup instructions, architecture diagrams, and tech stack badges.\n3. Show consistent commit history demonstrating steady learning.',
      skills: ['Git'],
    },
    {
      title: 'A Beginner’s Guide to Technical Coding Interviews',
      category: 'Interview Tips',
      summary: 'How to approach algorithm challenges, communicate thought processes, and answer system design basics.',
      content: '## Nailing Technical Interviews\nInterviewers care more about your problem-solving process than memorizing syntax.\n\n- Clarify constraints before writing code.\n- Talk through edge cases (empty inputs, nulls, high volume).\n- Test your code step-by-step with a sample trace.',
      skills: ['Node.js'],
    },
    {
      title: 'Building REST APIs with Express & Node.js',
      category: 'Backend',
      summary: 'Learn routing, middleware, error handling, and clean REST conventions using Express and Node.js.',
      content: '## REST API Design with Express\nExpress provides a minimal layer over Node.js HTTP servers for building predictable APIs.\n\n### Core Concepts\n- **Routers**: Group endpoints cleanly by resource (`/jobs`, `/candidate`).\n- **Middleware**: Centralize JWT authentication and validation.\n- **Status Codes**: Return `201` on creation, `400` on validation errors, and `404` when records are missing.',
      skills: ['Express', 'Node.js'],
    },
    {
      title: 'PostgreSQL & Relational Schema Basics for Interns',
      category: 'Database',
      summary: 'Understand primary keys, foreign keys, joins, and indexing in PostgreSQL.',
      content: '## Mastering PostgreSQL Fundamentals\nRelational databases enforce data integrity using schemas and foreign key relationships.\n\n### Key Takeaways\n- Use UUIDs or serial keys for unique row identity.\n- Model many-to-many relationships cleanly with junction tables.\n- Add unique composite constraints to prevent duplicate rows.',
      skills: ['PostgreSQL'],
    },
    {
      title: 'NoSQL Data Modeling with MongoDB',
      category: 'Database',
      summary: 'When to embed documents versus reference collections in MongoDB.',
      content: '## Document Databases in Practice\nMongoDB stores flexible JSON-like documents, making rapid prototyping easy.\n\n### Best Practices\n- Embed closely coupled sub-documents accessed together.\n- Reference separate collections when entities grow unbounded.\n- Index frequently queried fields for fast reads.',
      skills: ['MongoDB'],
    },
    {
      title: 'Modern React, Next.js & Responsive HTML/CSS',
      category: 'Frontend',
      summary: 'Component composition, React hooks, Next.js App Router, and mobile-first CSS layouts.',
      content: '## Building Modern Web UIs\nModern frontend teams combine semantic HTML/CSS with reusable React and Next.js components.\n\n### Essentials\n- Keep UI state predictable with `useState` and `useEffect`.\n- Use Next.js Server Components where data fetching does not require client state.\n- Build responsive grids using Flexbox and Tailwind CSS utilities.',
      skills: ['React', 'Next.js', 'HTML/CSS'],
    },
    {
      title: 'Python & FastAPI Quickstart for Junior Devs',
      category: 'Backend',
      summary: 'Build fast, type-validated REST APIs in Python using FastAPI and Pydantic models.',
      content: '## Why Teams Love FastAPI\nFastAPI combines Python type hints with automatic OpenAPI documentation.\n\n### Getting Started\n- Define request and response schemas with Pydantic `BaseModel`.\n- Use async route handlers for high-concurrency I/O.\n- Test endpoints instantly via the built-in `/docs` Swagger UI.',
      skills: ['Python', 'FastAPI'],
    },
    {
      title: 'Automated API & Unit Testing with Jest',
      category: 'QA & Testing',
      summary: 'Write reliable unit and integration tests with Jest assertions, mocks, and edge-case checks.',
      content: '## Confidence Through Automated Tests\nTesting catches regressions before code reaches production.\n\n### Testing Checklist\n- Test both happy paths (`200`/`201`) and negative validation cases (`400`/`401`/`403`).\n- Keep each test isolated and repeatable.\n- Assert response shapes, not just status codes.',
      skills: ['Jest'],
    },
    {
      title: 'Essential Linux Commands for Developers',
      category: 'DevOps & Cloud',
      summary: 'Navigate servers, inspect logs, manage processes, and check open ports from the terminal.',
      content: '## Terminal Fluency on Linux\nBackend and DevOps interns work in Linux shells daily.\n\n### Must-Know Commands\n- `grep` / `rg` to search logs and code.\n- `lsof -i :8000` to inspect running ports.\n- `chmod`, `ps`, and `tail -f` for permissions and process debugging.',
      skills: ['Linux'],
    },
    {
      title: 'Cross-Platform & Native Mobile Foundations',
      category: 'Mobile Development',
      summary: 'Compare React Native, Kotlin (Android), and Swift (iOS) fundamentals for mobile internships.',
      content: '## Choosing Your Mobile Stack\nUnderstanding both cross-platform and native ecosystems makes you a stronger mobile candidate.\n\n### Core Areas\n- **React Native**: JavaScript/TypeScript UI bridged to native views.\n- **Kotlin**: Modern type-safe language for Android Jetpack Compose.\n- **Swift**: Safe, fast native UI development with SwiftUI on iOS.',
      skills: ['React Native', 'Swift', 'Kotlin'],
    },
  ];

  for (const g of guidesData) {
    const guide = await prisma.preparationGuide.create({
      data: {
        title: g.title,
        categoryId: getCategoryId(g.category),
        summary: g.summary,
        content: g.content,
      },
    });

    for (const skillName of g.skills) {
      const skillId = skillMap.get(skillName);
      if (skillId) {
        await prisma.preparationGuideSkill.create({
          data: {
            preparationGuideId: guide.id,
            skillId,
          },
        });
      }
    }
  }

  // 6. Seed Sample Application & Saved Job
  console.log('Seeding initial application and saved job for Sokha...');
  // Sokha applied to Job 1 (Junior Flutter Developer Intern), match_score: 67
  await prisma.jobApplication.create({
    data: {
      candidateProfileId: candidateProfile.id,
      jobListingId: job1.id,
      matchScore: 67,
      status: ApplicationStatus.SUBMITTED,
    },
  });

  // Sokha saved Job 2 (Junior Backend Developer)
  await prisma.savedJob.create({
    data: {
      candidateProfileId: candidateProfile.id,
      jobListingId: job2.id,
    },
  });

  console.log('Database seeding successfully finished!');
}

main()
  .catch((e) => {
    console.error('Error seeding database:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
