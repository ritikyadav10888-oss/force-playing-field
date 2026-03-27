import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { PassportStrategy } from '@nestjs/passport';
import { ExtractJwt, Strategy } from 'passport-jwt';

@Injectable()
export class SupabaseStrategy extends PassportStrategy(Strategy, 'supabase') {
  constructor(private configService: ConfigService) {
    super({
      jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
      ignoreExpiration: false,
      secretOrKey: configService.get<string>('SUPABASE_JWT_SECRET') || 'your-supabase-jwt-secret',
    });
  }

  async validate(payload: any) {
    // Supabase JWT payload contains user info
    // You can attach custom data here
    return { 
      userId: payload.sub, 
      email: payload.email,
      role: payload.role || 'user' 
    };
  }
}
