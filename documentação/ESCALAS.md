# Escalas

## Preparar o Supabase

Execute `scripts/criar_tabela_escalas_eventos.sql` depois de instalar as
políticas base de `scripts/supabase_rls_policies.sql`. As políticas da tabela
de escalas permitem acesso somente a usuários ativos de nível 3 ou 4.

## Uso atual

O calendário de 2027 ainda não está no repositório, então eventos são
cadastrados manualmente na página **Escalas → Configurar e gerar escala**.
Quando o arquivo chegar, a entrada manual poderá ser ligada ao calendário sem
alterar o mecanismo de geração e o histórico.

Atendimento/consultas permite configurar as quantidades e horários de Grau
vermelho, Oju, Grau laranja e cambonos. Oju aceita de zero a três participantes.
A cambona indica quais grupos têm tarefas com bebida; Oju não pode ocupar essas
vagas.

Festas permitem criar um ou mais grupos de arrumação, cada qual com horário,
quantidade e indicação de tarefa com bebida, além da quantidade e horário da
desarrumação.

O gerador considera membros ativos e estagiários, exclui flutuantes e prioriza
quem está há mais tempo sem escala. A mesma pessoa não recebe duas vagas no
mesmo evento e há um intervalo global mínimo de três meses entre designações,
independente do tipo de escala. Se não houver pessoas elegíveis suficientes, a
geração falha com uma mensagem em vez de salvar uma escala incompleta.

O histórico permite alterar data, título, horário e responsáveis e enviar a
escala como notificação push para todos os dispositivos inscritos no app.
