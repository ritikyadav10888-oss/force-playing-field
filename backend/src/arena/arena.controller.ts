import { Controller, Get, Post, Body, Param } from '@nestjs/common';
import { ArenaService } from './arena.service';

@Controller('arenas')
export class ArenaController {
  constructor(private readonly arenaService: ArenaService) {}

  @Get()
  async findAll() {
    return this.arenaService.findAll();
  }

  @Get(':id')
  async findOne(@Param('id') id: string) {
    return this.arenaService.findOne(id);
  }

  @Post()
  async create(@Body() arenaData: any) {
    return this.arenaService.create(arenaData);
  }
}
