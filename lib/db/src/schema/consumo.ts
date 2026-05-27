import { pgTable, serial, text, boolean, timestamp, numeric, integer, pgEnum } from "drizzle-orm/pg-core";
import { createInsertSchema } from "drizzle-zod";
import { z } from "zod/v4";

export const frequenciaEnum = pgEnum("frequencia_enum", [
  "diario", "semanal", "quinzenal", "mensal", "dia_semana"
]);

export const consumoProgramadoTable = pgTable("consumo_programado", {
  id: serial("id").primaryKey(),
  material_id: integer("material_id").notNull(),
  codv2: text("codv2").notNull(),
  descricao: text("descricao").notNull(),
  quantidade_deduzir: numeric("quantidade_deduzir", { precision: 15, scale: 4 }).notNull(),
  unidade: text("unidade").notNull(),
  setor_id: integer("setor_id"),
  frequencia: frequenciaEnum("frequencia").notNull(),
  hora_execucao: text("hora_execucao").notNull().default("08:00"),
  dia_semana: integer("dia_semana"),
  dia_mes: integer("dia_mes"),
  proxima_execucao: timestamp("proxima_execucao"),
  ultima_execucao: timestamp("ultima_execucao"),
  observacoes: text("observacoes"),
  ativo: boolean("ativo").notNull().default(true),
  created_at: timestamp("created_at").notNull().defaultNow(),
  updated_at: timestamp("updated_at").notNull().defaultNow(),
});

export const alertasEstoqueTable = pgTable("alertas_estoque", {
  id: serial("id").primaryKey(),
  material_id: integer("material_id"),
  codv2: text("codv2"),
  nivel: text("nivel").notNull().default("warning"),
  mensagem: text("mensagem").notNull(),
  limiar_estoque: numeric("limiar_estoque", { precision: 15, scale: 4 }),
  resolvido: boolean("resolvido").notNull().default(false),
  resolvido_em: timestamp("resolvido_em"),
  created_at: timestamp("created_at").notNull().defaultNow(),
});

export const insertConsumoProgramadoSchema = createInsertSchema(consumoProgramadoTable).omit({ id: true, created_at: true, updated_at: true });
export type InsertConsumoProgramado = z.infer<typeof insertConsumoProgramadoSchema>;
export type ConsumoProgramado = typeof consumoProgramadoTable.$inferSelect;
