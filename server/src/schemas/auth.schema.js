const { z } = require('zod');

const loginSchema = z.object({
  email: z.string({ required_error: 'Informe e-mail e senha.' }).trim().email('E-mail inválido.'),
  password: z
    .string({ required_error: 'Informe e-mail e senha.' })
    .min(1, 'Informe e-mail e senha.'),
});

const registerSchema = z.object({
  name: z.string().trim().min(3, 'Informe nome, e-mail e senha.'),
  email: z.string().trim().email('E-mail inválido.'),
  password: z.string().min(6, 'A senha deve ter ao menos 6 caracteres.'),
  cardType: z.enum(['Comum', 'Estudantil', 'Idoso', 'PCD']).optional(),
});

const setPasswordSchema = z.object({
  password: z.string().min(6, 'A senha deve ter ao menos 6 caracteres.'),
});

const refreshSchema = z.object({
  refreshToken: z
    .string({ required_error: 'Refresh token ausente.' })
    .min(20, 'Refresh token inválido.'),
});

module.exports = { loginSchema, registerSchema, setPasswordSchema, refreshSchema };
