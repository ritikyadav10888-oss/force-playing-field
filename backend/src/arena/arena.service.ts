import { Injectable } from '@nestjs/common';
import { SupabaseService } from '../supabase/supabase.service';

@Injectable()
export class ArenaService {
  constructor(private supabaseService: SupabaseService) {}

  async findAll() {
    const { data, error } = await this.supabaseService
      .getClient()
      .from('arenas')
      .select('*')
      .eq('is_active', true);

    if (error) throw error;
    return data;
  }

  async findOne(id: string) {
    const { data, error } = await this.supabaseService
      .getClient()
      .from('arenas')
      .select('*, arena_slots(*)')
      .eq('id', id)
      .single();

    if (error) throw error;
    return data;
  }

  async create(arenaData: any) {
    const { data, error } = await this.supabaseService
      .getClient()
      .from('arenas')
      .insert([arenaData])
      .select();

    if (error) throw error;
    return data[0];
  }
}
