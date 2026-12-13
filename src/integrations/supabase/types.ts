export type Json = string | number | boolean | null | { [key: string]: Json | undefined } | Json[];

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "14.18";
  };
  public: {
    Tables: {
      app_state: {
        Row: {
          data: NonNullable<Json>;
          key: string;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          data: NonNullable<Json>;
          key: string;
          updated_at?: string;
        };
        Update: {
          data?: NonNullable<Json>;
          key?: string;
          updated_at?: string;
        };
        Relationships: [];
      };
      production_approval_events: {
        Row: {
          actor: string;
          created_at: string;
          decision: string;
          event_key: string | null;
          id: string;
          note: string | null;
          occurred_at: string | null;
          production_id: string;
          version_number: number | null;
        };
        ComputedFields: never;
        Insert: {
          actor?: string;
          created_at?: string;
          decision: string;
          event_key?: string | null;
          id?: string;
          note?: string | null;
          occurred_at?: string | null;
          production_id: string;
          version_number?: number | null;
        };
        Update: {
          actor?: string;
          created_at?: string;
          decision?: string;
          event_key?: string | null;
          id?: string;
          note?: string | null;
          occurred_at?: string | null;
          production_id?: string;
          version_number?: number | null;
        };
        Relationships: [
          {
            foreignKeyName: "production_approval_events_production_id_fkey";
            columns: ["production_id"];
            isOneToOne: false;
            referencedRelation: "production_items";
            referencedColumns: ["id"];
          },
        ];
      };
      production_item_versions: {
        Row: {
          change_label: string;
          created_at: string;
          created_by: string | null;
          id: string;
          production_id: string;
          snapshot: NonNullable<Json>;
          version_number: number;
        };
        ComputedFields: never;
        Insert: {
          change_label?: string;
          created_at?: string;
          created_by?: string | null;
          id?: string;
          production_id: string;
          snapshot: NonNullable<Json>;
          version_number: number;
        };
        Update: {
          change_label?: string;
          created_at?: string;
          created_by?: string | null;
          id?: string;
          production_id?: string;
          snapshot?: NonNullable<Json>;
          version_number?: number;
        };
        Relationships: [
          {
            foreignKeyName: "production_item_versions_production_id_fkey";
            columns: ["production_id"];
            isOneToOne: false;
            referencedRelation: "production_items";
            referencedColumns: ["id"];
          },
        ];
      };
      production_items: {
        Row: {
          active_version: number;
          approval_status: string | null;
          brief: NonNullable<Json>;
          content: NonNullable<Json>;
          created_at: string;
          destinations: NonNullable<Json>;
          id: string;
          output_family: string;
          output_type: string;
          production_status: string;
          review_note: string | null;
          situation_name: string | null;
          situation_slug: string | null;
          snapshot: NonNullable<Json>;
          source: string;
          strategy_slug: string | null;
          strategy_title: string | null;
          submitted_at: string | null;
          submitted_by: string | null;
          submitted_day: string | null;
          title: string;
          updated_at: string;
          variant: number;
        };
        ComputedFields: never;
        Insert: {
          active_version?: number;
          approval_status?: string | null;
          brief?: NonNullable<Json>;
          content?: NonNullable<Json>;
          created_at?: string;
          destinations?: NonNullable<Json>;
          id: string;
          output_family?: string;
          output_type?: string;
          production_status?: string;
          review_note?: string | null;
          situation_name?: string | null;
          situation_slug?: string | null;
          snapshot?: NonNullable<Json>;
          source?: string;
          strategy_slug?: string | null;
          strategy_title?: string | null;
          submitted_at?: string | null;
          submitted_by?: string | null;
          submitted_day?: string | null;
          title?: string;
          updated_at?: string;
          variant?: number;
        };
        Update: {
          active_version?: number;
          approval_status?: string | null;
          brief?: NonNullable<Json>;
          content?: NonNullable<Json>;
          created_at?: string;
          destinations?: NonNullable<Json>;
          id?: string;
          output_family?: string;
          output_type?: string;
          production_status?: string;
          review_note?: string | null;
          situation_name?: string | null;
          situation_slug?: string | null;
          snapshot?: NonNullable<Json>;
          source?: string;
          strategy_slug?: string | null;
          strategy_title?: string | null;
          submitted_at?: string | null;
          submitted_by?: string | null;
          submitted_day?: string | null;
          title?: string;
          updated_at?: string;
          variant?: number;
        };
        Relationships: [];
      };
      production_prompt_templates: {
        Row: {
          created_at: string;
          id: string;
          output_family: string;
          output_type: string;
          prompt_text: string;
          updated_at: string;
          updated_by: string | null;
          version: number;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          id?: string;
          output_family: string;
          output_type: string;
          prompt_text: string;
          updated_at?: string;
          updated_by?: string | null;
          version?: number;
        };
        Update: {
          created_at?: string;
          id?: string;
          output_family?: string;
          output_type?: string;
          prompt_text?: string;
          updated_at?: string;
          updated_by?: string | null;
          version?: number;
        };
        Relationships: [];
      };
      production_snapshot_imports: {
        Row: {
          id: string;
          imported_at: string;
          item_count: number;
          notes: string;
          payload: NonNullable<Json>;
          snapshot_key: string;
          source: string;
        };
        ComputedFields: never;
        Insert: {
          id?: string;
          imported_at?: string;
          item_count: number;
          notes?: string;
          payload: NonNullable<Json>;
          snapshot_key: string;
          source: string;
        };
        Update: {
          id?: string;
          imported_at?: string;
          item_count?: number;
          notes?: string;
          payload?: NonNullable<Json>;
          snapshot_key?: string;
          source?: string;
        };
        Relationships: [];
      };
      situasi_account_profiles: {
        Row: {
          activity_change: string | null;
          ai_insight: string | null;
          behavior_change: NonNullable<Json>;
          created_at: string;
          dominant_topic: string | null;
          first_detected_at: string | null;
          interactions_monitored: number;
          mentions: number;
          metadata: NonNullable<Json>;
          platform: string | null;
          posts_monitored: number;
          profile_url: string | null;
          status: string | null;
          updated_at: string;
          username: string;
        };
        ComputedFields: never;
        Insert: {
          activity_change?: string | null;
          ai_insight?: string | null;
          behavior_change?: NonNullable<Json>;
          created_at?: string;
          dominant_topic?: string | null;
          first_detected_at?: string | null;
          interactions_monitored?: number;
          mentions?: number;
          metadata?: NonNullable<Json>;
          platform?: string | null;
          posts_monitored?: number;
          profile_url?: string | null;
          status?: string | null;
          updated_at?: string;
          username: string;
        };
        Update: {
          activity_change?: string | null;
          ai_insight?: string | null;
          behavior_change?: NonNullable<Json>;
          created_at?: string;
          dominant_topic?: string | null;
          first_detected_at?: string | null;
          interactions_monitored?: number;
          mentions?: number;
          metadata?: NonNullable<Json>;
          platform?: string | null;
          posts_monitored?: number;
          profile_url?: string | null;
          status?: string | null;
          updated_at?: string;
          username?: string;
        };
        Relationships: [];
      };
      situasi_account_relations: {
        Row: {
          created_at: string;
          id: string;
          interactions: number;
          related_username: string;
          relation_type: string | null;
          username: string;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          id?: string;
          interactions?: number;
          related_username: string;
          relation_type?: string | null;
          username: string;
        };
        Update: {
          created_at?: string;
          id?: string;
          interactions?: number;
          related_username?: string;
          relation_type?: string | null;
          username?: string;
        };
        Relationships: [
          {
            foreignKeyName: "situasi_account_relations_username_fkey";
            columns: ["username"];
            isOneToOne: false;
            referencedRelation: "situasi_account_profiles";
            referencedColumns: ["username"];
          },
        ];
      };
      situasi_account_uploads: {
        Row: {
          content: string;
          created_at: string;
          id: string;
          interactions: number;
          source_url: string | null;
          topic: string | null;
          upload_date: string | null;
          username: string;
        };
        ComputedFields: never;
        Insert: {
          content: string;
          created_at?: string;
          id?: string;
          interactions?: number;
          source_url?: string | null;
          topic?: string | null;
          upload_date?: string | null;
          username: string;
        };
        Update: {
          content?: string;
          created_at?: string;
          id?: string;
          interactions?: number;
          source_url?: string | null;
          topic?: string | null;
          upload_date?: string | null;
          username?: string;
        };
        Relationships: [
          {
            foreignKeyName: "situasi_account_uploads_username_fkey";
            columns: ["username"];
            isOneToOne: false;
            referencedRelation: "situasi_account_profiles";
            referencedColumns: ["username"];
          },
        ];
      };
      situasi_actors: {
        Row: {
          actor_name: string;
          category: string | null;
          cluster_name: string | null;
          created_at: string;
          dominant_narrative: string | null;
          id: string;
          influence: string | null;
          interactions: number;
          metadata: NonNullable<Json>;
          platform: string | null;
          reach: number | null;
          topic_slug: string | null;
        };
        ComputedFields: never;
        Insert: {
          actor_name: string;
          category?: string | null;
          cluster_name?: string | null;
          created_at?: string;
          dominant_narrative?: string | null;
          id?: string;
          influence?: string | null;
          interactions?: number;
          metadata?: NonNullable<Json>;
          platform?: string | null;
          reach?: number | null;
          topic_slug?: string | null;
        };
        Update: {
          actor_name?: string;
          category?: string | null;
          cluster_name?: string | null;
          created_at?: string;
          dominant_narrative?: string | null;
          id?: string;
          influence?: string | null;
          interactions?: number;
          metadata?: NonNullable<Json>;
          platform?: string | null;
          reach?: number | null;
          topic_slug?: string | null;
        };
        Relationships: [];
      };
      situasi_apify_ingestion_runs: {
        Row: {
          actor_id: string;
          actor_run_id: string | null;
          dataset_id: string | null;
          duplicates_skipped: number;
          errors: NonNullable<Json>;
          finished_at: string | null;
          id: string;
          items_saved: number;
          items_seen: number;
          metadata: NonNullable<Json>;
          observations_inserted: number;
          source_category: string;
          started_at: string;
          status: string;
          unmatched_items: number;
        };
        ComputedFields: never;
        Insert: {
          actor_id: string;
          actor_run_id?: string | null;
          dataset_id?: string | null;
          duplicates_skipped?: number;
          errors?: NonNullable<Json>;
          finished_at?: string | null;
          id?: string;
          items_saved?: number;
          items_seen?: number;
          metadata?: NonNullable<Json>;
          observations_inserted?: number;
          source_category: string;
          started_at?: string;
          status?: string;
          unmatched_items?: number;
        };
        Update: {
          actor_id?: string;
          actor_run_id?: string | null;
          dataset_id?: string | null;
          duplicates_skipped?: number;
          errors?: NonNullable<Json>;
          finished_at?: string | null;
          id?: string;
          items_saved?: number;
          items_seen?: number;
          metadata?: NonNullable<Json>;
          observations_inserted?: number;
          source_category?: string;
          started_at?: string;
          status?: string;
          unmatched_items?: number;
        };
        Relationships: [];
      };
      situasi_apify_items: {
        Row: {
          actor_name: string | null;
          content: string;
          created_at: string;
          id: string;
          item_hash: string;
          match_status: string;
          platform: string | null;
          province: string | null;
          published_at: string | null;
          raw_item: NonNullable<Json>;
          region: string | null;
          run_id: string | null;
          source_category: string;
          source_name: string | null;
          source_url: string | null;
          title: string | null;
          topic_slug: string | null;
        };
        ComputedFields: never;
        Insert: {
          actor_name?: string | null;
          content: string;
          created_at?: string;
          id?: string;
          item_hash: string;
          match_status?: string;
          platform?: string | null;
          province?: string | null;
          published_at?: string | null;
          raw_item?: NonNullable<Json>;
          region?: string | null;
          run_id?: string | null;
          source_category: string;
          source_name?: string | null;
          source_url?: string | null;
          title?: string | null;
          topic_slug?: string | null;
        };
        Update: {
          actor_name?: string | null;
          content?: string;
          created_at?: string;
          id?: string;
          item_hash?: string;
          match_status?: string;
          platform?: string | null;
          province?: string | null;
          published_at?: string | null;
          raw_item?: NonNullable<Json>;
          region?: string | null;
          run_id?: string | null;
          source_category?: string;
          source_name?: string | null;
          source_url?: string | null;
          title?: string | null;
          topic_slug?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: "situasi_apify_items_run_id_fkey";
            columns: ["run_id"];
            isOneToOne: false;
            referencedRelation: "situasi_apify_ingestion_runs";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "situasi_apify_items_topic_slug_fkey";
            columns: ["topic_slug"];
            isOneToOne: false;
            referencedRelation: "situasi_system_findings";
            referencedColumns: ["slug"];
          },
        ];
      };
      situasi_clusters: {
        Row: {
          cluster_name: string;
          created_at: string;
          focus: string | null;
          id: string;
          member_count: number;
          metadata: NonNullable<Json>;
          topic_slug: string | null;
        };
        ComputedFields: never;
        Insert: {
          cluster_name: string;
          created_at?: string;
          focus?: string | null;
          id?: string;
          member_count?: number;
          metadata?: NonNullable<Json>;
          topic_slug?: string | null;
        };
        Update: {
          cluster_name?: string;
          created_at?: string;
          focus?: string | null;
          id?: string;
          member_count?: number;
          metadata?: NonNullable<Json>;
          topic_slug?: string | null;
        };
        Relationships: [];
      };
      situasi_comments: {
        Row: {
          actor: string | null;
          content: string;
          created_at: string;
          emotion: string | null;
          id: string;
          metadata: NonNullable<Json>;
          observed_at: string | null;
          parent_post: string | null;
          platform: string | null;
          sentiment: string | null;
          source_url: string | null;
          topic_slug: string | null;
        };
        ComputedFields: never;
        Insert: {
          actor?: string | null;
          content: string;
          created_at?: string;
          emotion?: string | null;
          id?: string;
          metadata?: NonNullable<Json>;
          observed_at?: string | null;
          parent_post?: string | null;
          platform?: string | null;
          sentiment?: string | null;
          source_url?: string | null;
          topic_slug?: string | null;
        };
        Update: {
          actor?: string | null;
          content?: string;
          created_at?: string;
          emotion?: string | null;
          id?: string;
          metadata?: NonNullable<Json>;
          observed_at?: string | null;
          parent_post?: string | null;
          platform?: string | null;
          sentiment?: string | null;
          source_url?: string | null;
          topic_slug?: string | null;
        };
        Relationships: [];
      };
      situasi_ews: {
        Row: {
          created_at: string;
          data_quality: string;
          evidence_count: number;
          first_detected_at: string | null;
          handling_status: string;
          last_calculated_at: string | null;
          last_observed_at: string | null;
          level: string;
          metadata: NonNullable<Json>;
          name: string;
          pic: string | null;
          reason: string | null;
          risk_score: number | null;
          slug: string;
          topic_slug: string | null;
          triggers: string[];
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          data_quality?: string;
          evidence_count?: number;
          first_detected_at?: string | null;
          handling_status?: string;
          last_calculated_at?: string | null;
          last_observed_at?: string | null;
          level?: string;
          metadata?: NonNullable<Json>;
          name: string;
          pic?: string | null;
          reason?: string | null;
          risk_score?: number | null;
          slug: string;
          topic_slug?: string | null;
          triggers?: string[];
          updated_at?: string;
        };
        Update: {
          created_at?: string;
          data_quality?: string;
          evidence_count?: number;
          first_detected_at?: string | null;
          handling_status?: string;
          last_calculated_at?: string | null;
          last_observed_at?: string | null;
          level?: string;
          metadata?: NonNullable<Json>;
          name?: string;
          pic?: string | null;
          reason?: string | null;
          risk_score?: number | null;
          slug?: string;
          topic_slug?: string | null;
          triggers?: string[];
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "situasi_ews_topic_slug_fkey";
            columns: ["topic_slug"];
            isOneToOne: false;
            referencedRelation: "situasi_system_findings";
            referencedColumns: ["slug"];
          },
        ];
      };
      situasi_ews_history: {
        Row: {
          actor: string | null;
          created_at: string;
          event: string;
          event_at: string;
          ews_slug: string;
          id: string;
          notes: string | null;
          status: string;
        };
        ComputedFields: never;
        Insert: {
          actor?: string | null;
          created_at?: string;
          event: string;
          event_at?: string;
          ews_slug: string;
          id?: string;
          notes?: string | null;
          status?: string;
        };
        Update: {
          actor?: string | null;
          created_at?: string;
          event?: string;
          event_at?: string;
          ews_slug?: string;
          id?: string;
          notes?: string | null;
          status?: string;
        };
        Relationships: [
          {
            foreignKeyName: "situasi_ews_history_ews_slug_fkey";
            columns: ["ews_slug"];
            isOneToOne: false;
            referencedRelation: "situasi_ews";
            referencedColumns: ["slug"];
          },
        ];
      };
      situasi_manipulation_contents: {
        Row: {
          actor: string | null;
          content: string;
          created_at: string;
          id: string;
          metadata: NonNullable<Json>;
          observed_at: string | null;
          pattern_id: string;
          platform: string | null;
          reason: string | null;
          source_url: string | null;
        };
        ComputedFields: never;
        Insert: {
          actor?: string | null;
          content: string;
          created_at?: string;
          id?: string;
          metadata?: NonNullable<Json>;
          observed_at?: string | null;
          pattern_id: string;
          platform?: string | null;
          reason?: string | null;
          source_url?: string | null;
        };
        Update: {
          actor?: string | null;
          content?: string;
          created_at?: string;
          id?: string;
          metadata?: NonNullable<Json>;
          observed_at?: string | null;
          pattern_id?: string;
          platform?: string | null;
          reason?: string | null;
          source_url?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: "situasi_manipulation_contents_pattern_id_fkey";
            columns: ["pattern_id"];
            isOneToOne: false;
            referencedRelation: "situasi_manipulation_patterns";
            referencedColumns: ["id"];
          },
        ];
      };
      situasi_manipulation_patterns: {
        Row: {
          created_at: string;
          description: string;
          detected_count: number;
          dominant_platform: string | null;
          example: string | null;
          id: string;
          metadata: NonNullable<Json>;
          name: string;
          related_narrative: string | null;
          topic_slug: string | null;
          trend: string | null;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          description?: string;
          detected_count?: number;
          dominant_platform?: string | null;
          example?: string | null;
          id: string;
          metadata?: NonNullable<Json>;
          name: string;
          related_narrative?: string | null;
          topic_slug?: string | null;
          trend?: string | null;
          updated_at?: string;
        };
        Update: {
          created_at?: string;
          description?: string;
          detected_count?: number;
          dominant_platform?: string | null;
          example?: string | null;
          id?: string;
          metadata?: NonNullable<Json>;
          name?: string;
          related_narrative?: string | null;
          topic_slug?: string | null;
          trend?: string | null;
          updated_at?: string;
        };
        Relationships: [];
      };
      situasi_narratives: {
        Row: {
          actor_count: number;
          created_at: string;
          growth_percent: number | null;
          id: string;
          metadata: NonNullable<Json>;
          name: string;
          status: string | null;
          topic_slug: string | null;
          volume: number;
        };
        ComputedFields: never;
        Insert: {
          actor_count?: number;
          created_at?: string;
          growth_percent?: number | null;
          id?: string;
          metadata?: NonNullable<Json>;
          name: string;
          status?: string | null;
          topic_slug?: string | null;
          volume?: number;
        };
        Update: {
          actor_count?: number;
          created_at?: string;
          growth_percent?: number | null;
          id?: string;
          metadata?: NonNullable<Json>;
          name?: string;
          status?: string | null;
          topic_slug?: string | null;
          volume?: number;
        };
        Relationships: [];
      };
      situasi_observations: {
        Row: {
          actor: string | null;
          content: string;
          created_at: string;
          emotion: string | null;
          id: string;
          metadata: NonNullable<Json>;
          narrative: string | null;
          observed_at: string | null;
          platform: string;
          region: string | null;
          risk: string | null;
          sentiment: string | null;
          source_url: string | null;
          topic_slug: string | null;
        };
        ComputedFields: never;
        Insert: {
          actor?: string | null;
          content: string;
          created_at?: string;
          emotion?: string | null;
          id?: string;
          metadata?: NonNullable<Json>;
          narrative?: string | null;
          observed_at?: string | null;
          platform?: string;
          region?: string | null;
          risk?: string | null;
          sentiment?: string | null;
          source_url?: string | null;
          topic_slug?: string | null;
        };
        Update: {
          actor?: string | null;
          content?: string;
          created_at?: string;
          emotion?: string | null;
          id?: string;
          metadata?: NonNullable<Json>;
          narrative?: string | null;
          observed_at?: string | null;
          platform?: string;
          region?: string | null;
          risk?: string | null;
          sentiment?: string | null;
          source_url?: string | null;
          topic_slug?: string | null;
        };
        Relationships: [];
      };
      situasi_region_metrics: {
        Row: {
          created_at: string;
          growth_percent: number | null;
          id: string;
          metadata: NonNullable<Json>;
          period_date: string | null;
          region_name: string;
          topic_slug: string | null;
          volume: number;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          growth_percent?: number | null;
          id?: string;
          metadata?: NonNullable<Json>;
          period_date?: string | null;
          region_name: string;
          topic_slug?: string | null;
          volume?: number;
        };
        Update: {
          created_at?: string;
          growth_percent?: number | null;
          id?: string;
          metadata?: NonNullable<Json>;
          period_date?: string | null;
          region_name?: string;
          topic_slug?: string | null;
          volume?: number;
        };
        Relationships: [];
      };
      situasi_risk_profiles: {
        Row: {
          active_regions: number;
          data_quality: string;
          dimensions: NonNullable<Json>;
          driving_narrative: string | null;
          evidence_count: number;
          factors: NonNullable<Json>;
          growing_regions: string | null;
          last_observed_at: string | null;
          negative_sentiment: string | null;
          new_actors: string | null;
          risk_details: NonNullable<Json>;
          risk_score: number | null;
          spread_potential: string | null;
          topic_slug: string;
          unusual_activity: string | null;
          updated_at: string;
          warning_count: number;
          warnings: NonNullable<Json>;
        };
        ComputedFields: never;
        Insert: {
          active_regions?: number;
          data_quality?: string;
          dimensions?: NonNullable<Json>;
          driving_narrative?: string | null;
          evidence_count?: number;
          factors?: NonNullable<Json>;
          growing_regions?: string | null;
          last_observed_at?: string | null;
          negative_sentiment?: string | null;
          new_actors?: string | null;
          risk_details?: NonNullable<Json>;
          risk_score?: number | null;
          spread_potential?: string | null;
          topic_slug: string;
          unusual_activity?: string | null;
          updated_at?: string;
          warning_count?: number;
          warnings?: NonNullable<Json>;
        };
        Update: {
          active_regions?: number;
          data_quality?: string;
          dimensions?: NonNullable<Json>;
          driving_narrative?: string | null;
          evidence_count?: number;
          factors?: NonNullable<Json>;
          growing_regions?: string | null;
          last_observed_at?: string | null;
          negative_sentiment?: string | null;
          new_actors?: string | null;
          risk_details?: NonNullable<Json>;
          risk_score?: number | null;
          spread_potential?: string | null;
          topic_slug?: string;
          unusual_activity?: string | null;
          updated_at?: string;
          warning_count?: number;
          warnings?: NonNullable<Json>;
        };
        Relationships: [
          {
            foreignKeyName: "situasi_risk_profiles_topic_slug_fkey";
            columns: ["topic_slug"];
            isOneToOne: true;
            referencedRelation: "situasi_system_findings";
            referencedColumns: ["slug"];
          },
        ];
      };
      situasi_rss_ingestion_runs: {
        Row: {
          articles_seen: number;
          duplicates_skipped: number;
          errors: NonNullable<Json>;
          feeds_checked: number;
          finished_at: string | null;
          id: string;
          metadata: NonNullable<Json>;
          observations_inserted: number;
          started_at: string;
          status: string;
          unmatched_articles: number;
        };
        ComputedFields: never;
        Insert: {
          articles_seen?: number;
          duplicates_skipped?: number;
          errors?: NonNullable<Json>;
          feeds_checked?: number;
          finished_at?: string | null;
          id?: string;
          metadata?: NonNullable<Json>;
          observations_inserted?: number;
          started_at?: string;
          status?: string;
          unmatched_articles?: number;
        };
        Update: {
          articles_seen?: number;
          duplicates_skipped?: number;
          errors?: NonNullable<Json>;
          feeds_checked?: number;
          finished_at?: string | null;
          id?: string;
          metadata?: NonNullable<Json>;
          observations_inserted?: number;
          started_at?: string;
          status?: string;
          unmatched_articles?: number;
        };
        Relationships: [];
      };
      situasi_sentiment_metrics: {
        Row: {
          created_at: string;
          id: string;
          item_count: number;
          percentage: number | null;
          period_date: string;
          platform: string | null;
          sentiment: string;
          topic_slug: string | null;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          id?: string;
          item_count?: number;
          percentage?: number | null;
          period_date?: string;
          platform?: string | null;
          sentiment: string;
          topic_slug?: string | null;
        };
        Update: {
          created_at?: string;
          id?: string;
          item_count?: number;
          percentage?: number | null;
          period_date?: string;
          platform?: string | null;
          sentiment?: string;
          topic_slug?: string | null;
        };
        Relationships: [];
      };
      situasi_system_findings: {
        Row: {
          actor_count: number;
          created_at: string;
          data_quality: string;
          description: string;
          detected_reason: string | null;
          dominant_narrative: string | null;
          evidence_count: number;
          growth: string | null;
          keywords: string[];
          last_observed_at: string | null;
          metadata: NonNullable<Json>;
          name: string;
          narrative_count: number;
          platforms: string[];
          region_scope: string;
          regions_growing: string | null;
          risk: string | null;
          risk_score: number | null;
          since_label: string;
          slug: string;
          status: string;
          triggers: string[];
          updated_at: string;
          volume: number;
          warning_status: string | null;
        };
        ComputedFields: never;
        Insert: {
          actor_count?: number;
          created_at?: string;
          data_quality?: string;
          description?: string;
          detected_reason?: string | null;
          dominant_narrative?: string | null;
          evidence_count?: number;
          growth?: string | null;
          keywords?: string[];
          last_observed_at?: string | null;
          metadata?: NonNullable<Json>;
          name: string;
          narrative_count?: number;
          platforms?: string[];
          region_scope?: string;
          regions_growing?: string | null;
          risk?: string | null;
          risk_score?: number | null;
          since_label?: string;
          slug: string;
          status?: string;
          triggers?: string[];
          updated_at?: string;
          volume?: number;
          warning_status?: string | null;
        };
        Update: {
          actor_count?: number;
          created_at?: string;
          data_quality?: string;
          description?: string;
          detected_reason?: string | null;
          dominant_narrative?: string | null;
          evidence_count?: number;
          growth?: string | null;
          keywords?: string[];
          last_observed_at?: string | null;
          metadata?: NonNullable<Json>;
          name?: string;
          narrative_count?: number;
          platforms?: string[];
          region_scope?: string;
          regions_growing?: string | null;
          risk?: string | null;
          risk_score?: number | null;
          since_label?: string;
          slug?: string;
          status?: string;
          triggers?: string[];
          updated_at?: string;
          volume?: number;
          warning_status?: string | null;
        };
        Relationships: [];
      };
      situasi_topic_monitoring: {
        Row: {
          finding_slug: string;
          id: string;
          monitored_at: string;
          monitored_by: string | null;
          notes: string | null;
        };
        ComputedFields: never;
        Insert: {
          finding_slug: string;
          id?: string;
          monitored_at?: string;
          monitored_by?: string | null;
          notes?: string | null;
        };
        Update: {
          finding_slug?: string;
          id?: string;
          monitored_at?: string;
          monitored_by?: string | null;
          notes?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: "situasi_topic_monitoring_finding_slug_fkey";
            columns: ["finding_slug"];
            isOneToOne: true;
            referencedRelation: "situasi_system_findings";
            referencedColumns: ["slug"];
          },
        ];
      };
      situasi_topics: {
        Row: {
          actor_count: number;
          created_at: string;
          created_by: string | null;
          description: string;
          keywords: string[];
          metadata: NonNullable<Json>;
          name: string;
          narrative_count: number;
          platforms: string[];
          region_scope: string;
          risk: string | null;
          since_at: string | null;
          slug: string;
          source: string;
          status: string;
          updated_at: string;
          volume: number;
        };
        ComputedFields: never;
        Insert: {
          actor_count?: number;
          created_at?: string;
          created_by?: string | null;
          description?: string;
          keywords?: string[];
          metadata?: NonNullable<Json>;
          name: string;
          narrative_count?: number;
          platforms?: string[];
          region_scope?: string;
          risk?: string | null;
          since_at?: string | null;
          slug: string;
          source?: string;
          status?: string;
          updated_at?: string;
          volume?: number;
        };
        Update: {
          actor_count?: number;
          created_at?: string;
          created_by?: string | null;
          description?: string;
          keywords?: string[];
          metadata?: NonNullable<Json>;
          name?: string;
          narrative_count?: number;
          platforms?: string[];
          region_scope?: string;
          risk?: string | null;
          since_at?: string | null;
          slug?: string;
          source?: string;
          status?: string;
          updated_at?: string;
          volume?: number;
        };
        Relationships: [];
      };
      situasi_trend_points: {
        Row: {
          actual_volume: number | null;
          created_at: string;
          forecast_volume: number | null;
          id: string;
          metadata: NonNullable<Json>;
          period_date: string;
          topic_slug: string | null;
          volume: number;
        };
        ComputedFields: never;
        Insert: {
          actual_volume?: number | null;
          created_at?: string;
          forecast_volume?: number | null;
          id?: string;
          metadata?: NonNullable<Json>;
          period_date: string;
          topic_slug?: string | null;
          volume?: number;
        };
        Update: {
          actual_volume?: number | null;
          created_at?: string;
          forecast_volume?: number | null;
          id?: string;
          metadata?: NonNullable<Json>;
          period_date?: string;
          topic_slug?: string | null;
          volume?: number;
        };
        Relationships: [];
      };
      social_campaign_approvals: {
        Row: {
          actor: string;
          campaign_id: string;
          decided_at: string;
          decision: string;
          id: string;
          note: string | null;
          snapshot: NonNullable<Json>;
          user_id: string;
        };
        ComputedFields: never;
        Insert: {
          actor?: string;
          campaign_id: string;
          decided_at?: string;
          decision: string;
          id?: string;
          note?: string | null;
          snapshot?: NonNullable<Json>;
          user_id: string;
        };
        Update: {
          actor?: string;
          campaign_id?: string;
          decided_at?: string;
          decision?: string;
          id?: string;
          note?: string | null;
          snapshot?: NonNullable<Json>;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "social_campaign_approvals_campaign_owner_fkey";
            columns: ["campaign_id", "user_id"];
            isOneToOne: false;
            referencedRelation: "social_campaigns";
            referencedColumns: ["id", "user_id"];
          },
        ];
      };
      social_campaign_history: {
        Row: {
          campaign_id: string;
          event_text: string;
          id: string;
          occurred_at: string;
          snapshot: NonNullable<Json>;
          user_id: string;
        };
        ComputedFields: never;
        Insert: {
          campaign_id: string;
          event_text: string;
          id?: string;
          occurred_at?: string;
          snapshot?: NonNullable<Json>;
          user_id: string;
        };
        Update: {
          campaign_id?: string;
          event_text?: string;
          id?: string;
          occurred_at?: string;
          snapshot?: NonNullable<Json>;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "social_campaign_history_campaign_owner_fkey";
            columns: ["campaign_id", "user_id"];
            isOneToOne: false;
            referencedRelation: "social_campaigns";
            referencedColumns: ["id", "user_id"];
          },
        ];
      };
      social_campaign_posts: {
        Row: {
          account_key: string;
          asset_id: string;
          campaign_id: string;
          caption: string;
          created_at: string;
          error_message: string | null;
          execution_status: string;
          id: string;
          legacy_post_id: string;
          platform: string;
          prep_status: string;
          published_url: string | null;
          scheduled_date: string | null;
          scheduled_time: string | null;
          snapshot: NonNullable<Json>;
          updated_at: string;
          user_id: string;
        };
        ComputedFields: never;
        Insert: {
          account_key: string;
          asset_id: string;
          campaign_id: string;
          caption?: string;
          created_at?: string;
          error_message?: string | null;
          execution_status?: string;
          id?: string;
          legacy_post_id: string;
          platform: string;
          prep_status?: string;
          published_url?: string | null;
          scheduled_date?: string | null;
          scheduled_time?: string | null;
          snapshot?: NonNullable<Json>;
          updated_at?: string;
          user_id: string;
        };
        Update: {
          account_key?: string;
          asset_id?: string;
          campaign_id?: string;
          caption?: string;
          created_at?: string;
          error_message?: string | null;
          execution_status?: string;
          id?: string;
          legacy_post_id?: string;
          platform?: string;
          prep_status?: string;
          published_url?: string | null;
          scheduled_date?: string | null;
          scheduled_time?: string | null;
          snapshot?: NonNullable<Json>;
          updated_at?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "social_campaign_posts_campaign_owner_fkey";
            columns: ["campaign_id", "user_id"];
            isOneToOne: false;
            referencedRelation: "social_campaigns";
            referencedColumns: ["id", "user_id"];
          },
        ];
      };
      social_campaign_targets: {
        Row: {
          account_key: string;
          campaign_id: string;
          created_at: string;
          handle: string;
          id: string;
          platform: string;
          snapshot: NonNullable<Json>;
          user_id: string;
        };
        ComputedFields: never;
        Insert: {
          account_key: string;
          campaign_id: string;
          created_at?: string;
          handle: string;
          id?: string;
          platform: string;
          snapshot?: NonNullable<Json>;
          user_id: string;
        };
        Update: {
          account_key?: string;
          campaign_id?: string;
          created_at?: string;
          handle?: string;
          id?: string;
          platform?: string;
          snapshot?: NonNullable<Json>;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "social_campaign_targets_campaign_owner_fkey";
            columns: ["campaign_id", "user_id"];
            isOneToOne: false;
            referencedRelation: "social_campaigns";
            referencedColumns: ["id", "user_id"];
          },
        ];
      };
      social_campaigns: {
        Row: {
          approval_status: string | null;
          content_ids: string[];
          created_at: string;
          direction: string;
          id: string;
          legacy_id: string;
          name: string;
          platforms: string[];
          production_id: string;
          purpose: string[];
          snapshot: NonNullable<Json>;
          staggered: boolean;
          status: string;
          submitted_at: string | null;
          submitted_by: string | null;
          submitted_day: string | null;
          timing: NonNullable<Json>;
          updated_at: string;
          user_id: string;
        };
        ComputedFields: never;
        Insert: {
          approval_status?: string | null;
          content_ids?: string[];
          created_at?: string;
          direction?: string;
          id?: string;
          legacy_id: string;
          name: string;
          platforms?: string[];
          production_id?: string;
          purpose?: string[];
          snapshot?: NonNullable<Json>;
          staggered?: boolean;
          status?: string;
          submitted_at?: string | null;
          submitted_by?: string | null;
          submitted_day?: string | null;
          timing?: NonNullable<Json>;
          updated_at?: string;
          user_id: string;
        };
        Update: {
          approval_status?: string | null;
          content_ids?: string[];
          created_at?: string;
          direction?: string;
          id?: string;
          legacy_id?: string;
          name?: string;
          platforms?: string[];
          production_id?: string;
          purpose?: string[];
          snapshot?: NonNullable<Json>;
          staggered?: boolean;
          status?: string;
          submitted_at?: string | null;
          submitted_by?: string | null;
          submitted_day?: string | null;
          timing?: NonNullable<Json>;
          updated_at?: string;
          user_id?: string;
        };
        Relationships: [];
      };
      strategi_action_handoffs: {
        Row: {
          created_at: string;
          created_by: string | null;
          handoff_status: string;
          id: string;
          metadata: NonNullable<Json>;
          strategy_id: string;
          strategy_version: number | null;
          target_module: string;
          tasks: NonNullable<Json>;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          created_by?: string | null;
          handoff_status?: string;
          id?: string;
          metadata?: NonNullable<Json>;
          strategy_id: string;
          strategy_version?: number | null;
          target_module?: string;
          tasks?: NonNullable<Json>;
        };
        Update: {
          created_at?: string;
          created_by?: string | null;
          handoff_status?: string;
          id?: string;
          metadata?: NonNullable<Json>;
          strategy_id?: string;
          strategy_version?: number | null;
          target_module?: string;
          tasks?: NonNullable<Json>;
        };
        Relationships: [
          {
            foreignKeyName: "strategi_action_handoffs_strategy_id_fkey";
            columns: ["strategy_id"];
            isOneToOne: false;
            referencedRelation: "strategi_strategies";
            referencedColumns: ["id"];
          },
        ];
      };
      strategi_approval_events: {
        Row: {
          created_at: string;
          created_by: string | null;
          event_type: string;
          id: string;
          note: string | null;
          reviewer_id: string | null;
          reviewer_label: string | null;
          strategy_id: string;
          version_number: number | null;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          created_by?: string | null;
          event_type: string;
          id?: string;
          note?: string | null;
          reviewer_id?: string | null;
          reviewer_label?: string | null;
          strategy_id: string;
          version_number?: number | null;
        };
        Update: {
          created_at?: string;
          created_by?: string | null;
          event_type?: string;
          id?: string;
          note?: string | null;
          reviewer_id?: string | null;
          reviewer_label?: string | null;
          strategy_id?: string;
          version_number?: number | null;
        };
        Relationships: [
          {
            foreignKeyName: "strategi_approval_events_strategy_id_fkey";
            columns: ["strategy_id"];
            isOneToOne: false;
            referencedRelation: "strategi_strategies";
            referencedColumns: ["id"];
          },
        ];
      };
      strategi_archives: {
        Row: {
          archive_reason: string | null;
          archived_at: string;
          archived_by: string | null;
          id: string;
          snapshot: NonNullable<Json>;
          strategy_id: string;
          version_number: number | null;
        };
        ComputedFields: never;
        Insert: {
          archive_reason?: string | null;
          archived_at?: string;
          archived_by?: string | null;
          id?: string;
          snapshot: NonNullable<Json>;
          strategy_id: string;
          version_number?: number | null;
        };
        Update: {
          archive_reason?: string | null;
          archived_at?: string;
          archived_by?: string | null;
          id?: string;
          snapshot?: NonNullable<Json>;
          strategy_id?: string;
          version_number?: number | null;
        };
        Relationships: [
          {
            foreignKeyName: "strategi_archives_strategy_id_fkey";
            columns: ["strategy_id"];
            isOneToOne: false;
            referencedRelation: "strategi_strategies";
            referencedColumns: ["id"];
          },
        ];
      };
      strategi_evidence_sources: {
        Row: {
          classification: string;
          created_at: string;
          created_by: string | null;
          id: string;
          metadata: NonNullable<Json>;
          note: string | null;
          platform: string | null;
          source_name: string;
          source_time: string | null;
          source_url: string | null;
          statement: string;
          strategy_id: string;
          updated_at: string;
          verification_status: string;
        };
        ComputedFields: never;
        Insert: {
          classification?: string;
          created_at?: string;
          created_by?: string | null;
          id?: string;
          metadata?: NonNullable<Json>;
          note?: string | null;
          platform?: string | null;
          source_name: string;
          source_time?: string | null;
          source_url?: string | null;
          statement: string;
          strategy_id: string;
          updated_at?: string;
          verification_status?: string;
        };
        Update: {
          classification?: string;
          created_at?: string;
          created_by?: string | null;
          id?: string;
          metadata?: NonNullable<Json>;
          note?: string | null;
          platform?: string | null;
          source_name?: string;
          source_time?: string | null;
          source_url?: string | null;
          statement?: string;
          strategy_id?: string;
          updated_at?: string;
          verification_status?: string;
        };
        Relationships: [
          {
            foreignKeyName: "strategi_evidence_sources_strategy_id_fkey";
            columns: ["strategy_id"];
            isOneToOne: false;
            referencedRelation: "strategi_strategies";
            referencedColumns: ["id"];
          },
        ];
      };
      strategi_strategies: {
        Row: {
          approach: string | null;
          archived_at: string | null;
          audience: string | null;
          context: string | null;
          created_at: string;
          created_by: string | null;
          id: string;
          metadata: NonNullable<Json>;
          objective: string;
          platforms: NonNullable<Json>;
          region: string | null;
          situation_name: string | null;
          situation_slug: string | null;
          slug: string;
          source: string;
          status: string;
          title: string;
          updated_at: string;
          updated_by: string | null;
        };
        ComputedFields: never;
        Insert: {
          approach?: string | null;
          archived_at?: string | null;
          audience?: string | null;
          context?: string | null;
          created_at?: string;
          created_by?: string | null;
          id?: string;
          metadata?: NonNullable<Json>;
          objective?: string;
          platforms?: NonNullable<Json>;
          region?: string | null;
          situation_name?: string | null;
          situation_slug?: string | null;
          slug: string;
          source: string;
          status?: string;
          title: string;
          updated_at?: string;
          updated_by?: string | null;
        };
        Update: {
          approach?: string | null;
          archived_at?: string | null;
          audience?: string | null;
          context?: string | null;
          created_at?: string;
          created_by?: string | null;
          id?: string;
          metadata?: NonNullable<Json>;
          objective?: string;
          platforms?: NonNullable<Json>;
          region?: string | null;
          situation_name?: string | null;
          situation_slug?: string | null;
          slug?: string;
          source?: string;
          status?: string;
          title?: string;
          updated_at?: string;
          updated_by?: string | null;
        };
        Relationships: [];
      };
      strategi_strategy_versions: {
        Row: {
          change_note: string | null;
          created_at: string;
          created_by: string | null;
          id: string;
          snapshot: NonNullable<Json>;
          strategy_id: string;
          version_number: number;
        };
        ComputedFields: never;
        Insert: {
          change_note?: string | null;
          created_at?: string;
          created_by?: string | null;
          id?: string;
          snapshot: NonNullable<Json>;
          strategy_id: string;
          version_number: number;
        };
        Update: {
          change_note?: string | null;
          created_at?: string;
          created_by?: string | null;
          id?: string;
          snapshot?: NonNullable<Json>;
          strategy_id?: string;
          version_number?: number;
        };
        Relationships: [
          {
            foreignKeyName: "strategi_strategy_versions_strategy_id_fkey";
            columns: ["strategy_id"];
            isOneToOne: false;
            referencedRelation: "strategi_strategies";
            referencedColumns: ["id"];
          },
        ];
      };
    };
    Views: {
      [_ in never]: never;
    };
    Functions: {
      ingest_situasi_apify_observation: {
        Args: {
          p_actor: string;
          p_content: string;
          p_metadata?: Json;
          p_narrative: string;
          p_observed_at: string;
          p_platform: string;
          p_region?: string;
          p_source_url: string;
          p_topic_slug: string;
        };
        Returns: boolean;
      };
      ingest_situasi_rss_observation: {
        Args: {
          p_actor: string;
          p_content: string;
          p_metadata?: Json;
          p_narrative: string;
          p_observed_at: string;
          p_source_url: string;
          p_topic_slug: string;
        };
        Returns: boolean;
      };
      persist_social_campaign_atomic: {
        Args: {
          p_approvals?: Json;
          p_campaign: Json;
          p_history?: Json;
          p_posts?: Json;
          p_targets?: Json;
        };
        Returns: string;
      };
      production_save_item: { Args: { p_item: Json }; Returns: Json };
      refresh_situasi_ews_for_topic: {
        Args: { p_topic_slug: string };
        Returns: undefined;
      };
    };
    Enums: {
      [_ in never]: never;
    };
    CompositeTypes: {
      [_ in never]: never;
    };
  };
};

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">;

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">];

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R;
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] & DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R;
      }
      ? R
      : never
    : never;

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    keyof DefaultSchema["Tables"] | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I;
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I;
      }
      ? I
      : never
    : never;

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    keyof DefaultSchema["Tables"] | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U;
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U;
      }
      ? U
      : never
    : never;

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    keyof DefaultSchema["Enums"] | { schema: keyof DatabaseWithoutInternals },
  EnumName extends (DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never) = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never;

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    keyof DefaultSchema["CompositeTypes"] | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends (PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never) = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never;

export const Constants = {
  public: {
    Enums: {},
  },
} as const;
