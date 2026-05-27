import { pgTable, serial, text, boolean, timestamp } from "drizzle-orm/pg-core";
import { createInsertSchema } from "drizzle-zod";
import { z } from "zod/v4";

export const fornecedoresTable = pgTable("fornecedores", {
  id: serial("id").primaryKey(),
  razao_social: text("razao_social").notNull(),
  nome_fantasia: text("nome_fantasia"),
  cnpj: text("cnpj").notNull().unique(),
  email: text("email"),
  telefone: text("telefone"),
  whatsapp: text("whatsapp"),
  endereco: text("endereco"),
  numero: text("numero"),
  complemento: text("complemento"),
  bairro: text("bairro"),
  cidade: text("cidade"),
  estado: text("estado"),
  cep: text("cep"),
  situacao_receita: text("situacao_receita"),
  observacoes: text("observacoes"),
  contato_nome: text("contato_nome"),
  contato_email: text("contato_email"),
  contato_cargo: text("contato_cargo"),
  contato_telefone: text("contato_telefone"),
  ativo: boolean("ativo").notNull().default(true),
  foto: text("foto"),
  created_at: timestamp("created_at").notNull().defaultNow(),
  updated_at: timestamp("updated_at").notNull().defaultNow(),
});

export const insertFornecedorSchema = createInsertSchema(fornecedoresTable).omit({ id: true, created_at: true, updated_at: true });
export type InsertFornecedor = z.infer<typeof insertFornecedorSchema>;
export type Fornecedor = typeof fornecedoresTable.$inferSelect;
