const { z } = require('zod');

const amountMessage = 'Informe um valor entre R$ 1,00 e R$ 1.000,00.';

const rechargeSchema = z.object({
  amount: z.coerce
    .number({ invalid_type_error: amountMessage })
    .min(1, amountMessage)
    .max(1000, amountMessage),
  method: z.string().trim().max(40).optional().default('Pix'),
});

module.exports = { rechargeSchema };
