// Inicialização do cliente Supabase. Toda comunicação com o banco passa por aqui,
// nunca diretamente de dentro de componentes de interface (ver Doc. 17, princípio 5).

// Biblioteca local (vendor/LEIAME.md): sem CDN, versão fixa. Antes: carregada de um CDN externo (@supabase/supabase-js@2),
// que falhou com 404 em 16/12/2026 e deixou o site em branco.
import { createClient } from "../vendor/supabase-js.2.120.0.esm.js";
import { SUPABASE_URL, SUPABASE_ANON_KEY } from "./config.js";

export const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
