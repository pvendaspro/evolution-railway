FROM atendai/evolution-api:latest

# Fix 1: remove override:true so Railway env vars take precedence over baked-in .env
RUN sed -i 's/dotenv\.config({override:true})/dotenv.config()/' /app/runWithProvider.js 2>/dev/null || true
RUN sed -i 's/dotenv\.config({ override: true })/dotenv.config()/' /app/runWithProvider.js 2>/dev/null || true

# Fix 2: patch Prisma schema to use DATABASE_URL env var
RUN node -e "\
const fs=require('fs');\
try {\
  const s=fs.readFileSync('/app/prisma/postgresql-schema.prisma','utf8');\
  const f=s.replace(/url\s*=\s*(?:env\([^)]+\)|\"[^\"]*\")/g, 'url = env(\"DATABASE_URL\")');\
  fs.writeFileSync('/app/prisma/postgresql-schema.prisma', f);\
  console.log('Prisma schema patched');\
} catch(e) { console.log('patch failed:', e.message); }"

COPY docker-entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["node", "dist/server.js"]
