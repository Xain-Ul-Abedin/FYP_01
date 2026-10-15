import { createClient } from '@supabase/supabase-js';

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL || 'https://vxrndnshnwnlroradiyh.supabase.co';
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || 'sb_publishable_eMSt19RqF6sIGvjOq8htJw_8wnQ9nFN';

export const supabase = createClient(supabaseUrl, supabaseAnonKey);
