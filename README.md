# scriptfv

## Painel ImGui para Roblox

Um painel local em Luau inspirado no visual do ImGui, feito com componentes nativos do Roblox. Os controles ficam disponíveis no Studio e para todos os jogadores da versão que incluir o LocalScript.

## Testar no Roblox Studio

1. Em `StarterPlayer > StarterPlayerScripts`, crie um **LocalScript**.
2. Cole nele o conteúdo de `ImGui.client.luau` e pressione **Play**.
3. Digite um valor em **WalkSpeed** (1 a 2000) ou **JumpPower** (0 a 1000) e pressione Enter. Esses ajustes valem para o personagem atual.
4. Ative **Voar**. Use os controles de movimento para se deslocar e **E/Q** para subir/descer no teclado. O voo desliga quando o personagem sai.
5. Use **Shift direito** para alternar a janela ou os botões **−** e **Abrir painel**.

## Testar na experiência publicada

Coloque o mesmo LocalScript em `StarterPlayer > StarterPlayerScripts`, publique a atualização pelo Studio e entre no jogo pelo aplicativo do Roblox. O painel funciona da mesma forma em experiências de usuário e de grupo. Se a experiência controlar velocidade, pulo ou sprint pelo servidor, essa lógica pode sobrescrever os ajustes locais.

## Integrar a stamina

O botão **Stamina infinita** alterna o atributo local `DebugInfiniteStamina` no jogador. No código local de sprint da sua experiência, leia esse atributo ao verificar se o jogador pode correr e ao descontar stamina. Enquanto o atributo estiver habilitado, permita o sprint e pule o desconto. O Roblox não fornece uma barra de stamina padrão.

## Código-fonte

Abra `ImGui.client.luau` no GitHub e use **Raw** para copiar o código para o Studio.

No Roblox Studio, `loadstring` só está disponível em scripts de servidor. O painel usa `PlayerGui` no cliente e roda como `LocalScript`.
