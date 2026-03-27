import { Controller, Post, Body, HttpCode, HttpStatus } from '@nestjs/common';
import { AuthService } from './auth.service';

@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  @HttpCode(HttpStatus.OK)
  @Post('login')
  async signIn(@Body() body: any) {
    return this.authService.signIn(body.email, body.password);
  }

  @Post('register')
  async signUp(@Body() body: any) {
    return this.authService.signUp(body.email, body.password, body.metadata);
  }

  @Post('logout')
  async signOut() {
    return this.authService.signOut();
  }
}
