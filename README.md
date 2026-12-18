# shoal

Uma linha do tempo pequena, num arquivo Lua.

Coroutine esconde o tempo dentro do yield. Um clipe com duração e `sample(t)` deixa o tempo na mesa: dá para testar o meio do movimento sem rodar o relógio de verdade.

```lua
local shoal = require("shoal")

local fish = { x = 0 }
local play = shoal.play(shoal.tween(fish, { x = 10 }, 1, "smooth"))
play:step(0.5)
```

`tween`, `wait`, `call`, `seq` e `par`. As curvas prontas são `linear`, `smooth`, `in` e `out`. Dá para passar uma função no lugar do nome.

O tween lê o valor de partida na primeira amostra, não na hora em que o clipe é montado. A sequência depende disso: quando o segundo tween acorda, o primeiro já foi amostrado até o fim e o valor de chegada está no objeto.

`call` dispara uma vez. Andar para trás não desfaz. `play` só avança.

```
lua demo.lua
lua test_shoal.lua
```

O demo empurra um peixe por oito segundos. Os dois tweens andam juntos: um leva o `x`, o outro gira a fase da água.

```
~~ ><> ----~~~~~-------~~~~~------~~~~~------~
~~~ ><> --~~~~~------~~~~~-------~~~~~------~~
~~----- ><> ~~------~~~~~------~~~~~-------~~~
~------~~~~~ ><> -~~~~~~------~~~~~------~~~~~
-----~~~~~~------~ ><> -----~~~~~-------~~~~~-
----~~~~~------~~~~~~--- ><> ~~~------~~~~~---
---~~~~~------~~~~~------~~~~ ><> ---~~~~~----
-~~~~~-------~~~~~------~~~~~---- ><> ~~~-----
~~~~~------~~~~~-------~~~~~------ ><> ------~
```

Lua 5.4, sem dependência. O módulo é o `shoal.lua`.
