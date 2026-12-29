/// Situações de um provento que já caiu na conta. Ponto único: o Magic Number e
/// a Travessia usam este critério.
const _received = {'pago', 'recebido', 'confirmado', 'paid', 'confirmed'};

bool isReceivedIncome(String status) =>
    _received.contains(status.trim().toLowerCase());
