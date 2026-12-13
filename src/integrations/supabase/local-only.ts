/**
 * Explicit type contract for two objects that exist only in archived local migrations.
 * These definitions are separate from generated production Database types.
 * Production does not currently expose public.arsip_items or public.persist_strategi_handoff.
 */
import type { SupabaseClient } from "@supabase/supabase-js";
import { supabase } from "@/integrations/supabase/client";
import type { Json } from "./types";

type LocalOnlyDatabase = {
  public: {
    Tables: {
      arsip_items: {
        Row: {
          id: string;
          title: string;
          jenis: string;
          label: string;
          modul: string;
          reference_id: string | null;
          owner_name: string;
          unit_name: string;
          classification: string;
          snapshot: Json;
          created_by: string | null;
          updated_by: string | null;
          created_at: string;
          updated_at: string;
          search_document: string;
        };
        Insert: {
          id: string;
          title: string;
          jenis: string;
          label: string;
          modul: string;
          reference_id?: string | null;
          owner_name?: string;
          unit_name?: string;
          classification: string;
          snapshot: Json;
          created_by?: string | null;
          updated_by?: string | null;
          created_at?: string;
          updated_at?: string;
        };
        Update: {
          id?: string;
          title?: string;
          jenis?: string;
          label?: string;
          modul?: string;
          reference_id?: string | null;
          owner_name?: string;
          unit_name?: string;
          classification?: string;
          snapshot?: Json;
          created_by?: string | null;
          updated_by?: string | null;
          created_at?: string;
          updated_at?: string;
        };
        Relationships: [];
      };
    };
    Views: Record<never, never>;
    Functions: {
      persist_strategi_handoff: {
        Args: { p_strategy_slug: string; p_tasks: Json; p_metadata?: Json };
        Returns: undefined;
      };
    };
    Enums: Record<never, never>;
    CompositeTypes: Record<never, never>;
  };
};

export const localOnlySupabase = supabase as unknown as SupabaseClient<LocalOnlyDatabase>;
