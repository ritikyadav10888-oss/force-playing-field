import { Injectable, UnauthorizedException } from '@nestjs/common';
import { SupabaseService } from '../supabase/supabase.service';

@Injectable()
export class AuthService {
  constructor(private supabaseService: SupabaseService) {}

  async signIn(email: string, pass: string) {
    const { data, error } = await this.supabaseService
      .getClient()
      .auth.signInWithPassword({ email, password: pass });

    if (error) throw new UnauthorizedException(error.message);
    return data;
  }

  async signUp(email: string, pass: string, metadata: any) {
    const { data, error } = await this.supabaseService
      .getClient()
      .auth.signUp({
        email,
        password: pass,
        options: { data: metadata },
      });

    if (error) throw error;
    return data;
  }

  async signOut() {
    const { error } = await this.supabaseService.getClient().auth.signOut();
    if (error) throw error;
  }
}
