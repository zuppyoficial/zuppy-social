# Zuppy Social

Aplicação web React + Vite conectada ao projeto Supabase existente via `@supabase/supabase-js`. O navegador usa somente a chave pública anon/publishable; nunca use `service_role` no frontend.

## Publicação na Vercel pelo Android

1. Baixe `zuppy-social-source.zip` e extraia a pasta `zuppy-app` no celular. Se o gerenciador não extrair ZIP, instale um app de arquivos confiável e use a opção **Extrair**.
2. Crie uma conta no GitHub pelo navegador e crie um repositório novo e vazio chamado `zuppy-social`. O Supabase não é recriado.
3. Pelo navegador do celular, abra o GitHub, carregue os arquivos que estão dentro de `zuppy-app` (inclua pastas `src` e `supabase/migrations`) e faça commit. Não envie um arquivo `.env` com valores secretos. `.gitignore` já exclui `.env` e `node_modules`.
4. Entre em Vercel, escolha **Add New → Project**, importe o repositório `zuppy-social` e confirme o preset Vite. Build command: `npm run build`; output directory: `dist`.
5. Em **Settings → Environment Variables**, adicione para Production (e Preview, se desejar):
   - `VITE_SUPABASE_URL` = URL do projeto Supabase existente.
   - `VITE_SUPABASE_ANON_KEY` = chave pública anon legada ou `sb_publishable_...` desse mesmo projeto.
6. Faça Deploy. Depois, no painel Supabase em **Authentication → URL Configuration**, adicione o domínio Vercel a **Site URL** e **Redirect URLs** (inclua o domínio de preview se necessário). Para recuperação, inclua `https://SEU-DOMINIO/**`.
7. Teste com uma conta de teste nova — não use a conta administrativa para teste. O cadastro exige marcar aceite de Termos e Política, conforme o gatilho existente do banco.

## Alternativa Netlify

Importe o mesmo repositório, build command `npm run build`, publish directory `dist`, e configure as mesmas variáveis de ambiente. `netlify.toml` já contém o rewrite SPA.

## Desenvolvimento / build

Requer Node.js 18+.

```sh
npm install
cp .env.example .env
# edite .env com a URL e a chave pública anon do projeto existente
npm run dev
npm run build
npm run preview
```

O arquivo `vercel.json` reescreve rotas para `index.html`; `netlify.toml` inclui fallback SPA. A navegação atual é baseada em estado dentro do app, mas as regras evitam 404 em URLs profundas se rotas forem adicionadas.

## Migrações Supabase

Os arquivos em `supabase/migrations` refletem as quatro migrações já aplicadas no projeto existente. Não as execute outra vez manualmente nem as edite para publicar a interface. Não há exclusões nem recriação de tabelas nessas migrações.

## Estado e limites atuais

- Cadastro/login/logout, recuperação e atualização de senha usam Supabase Auth.
- Perfil, posts de texto, curtidas, comentários, follows, contadores, listas de conexões, solicitações de verificação e leitura de notificações usam as tabelas/RPCs existentes.
- Upload de foto/vídeo e Stories precisam de bucket e políticas de Storage; o projeto não tinha buckets na inspeção.
- Reels, menções/respostas, edição da equipe administrativa e o painel administrativo não estão implementados nesta UI. A estrutura e permissões administrativas já existentes no Supabase não foram removidas nem alteradas.
- Não há teste end-to-end incluído. Valide tudo primeiro com uma conta descartável e sem conceder privilégios de admin.
