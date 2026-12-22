# Ricardo Sousa — Wise Real Estate Oliveira do Hospital

Landing page estática (HTML, CSS e JS num único ficheiro) do consultor imobiliário Ricardo Sousa.

## Estrutura

```
index.html          página principal (CSS e JS embutidos)
404.html            página de erro (GitHub Pages usa este ficheiro automaticamente)
robots.txt          regras para motores de busca + ligação ao sitemap
sitemap.xml         mapa do site
CNAME               domínio próprio (ricardosousarealestate.com)
assets/
  ricardo.png           foto do consultor (também usada no og:image)
  wise-logo-nav.png     logo da barra de navegação
  wise-logo-card.webp   logo do cartão do consultor e do rodapé
  favicon.png           favicon e apple-touch-icon
  wise-logo-dark/white/gold.png   variantes do logo (a dark é usada no 404.html)
```

Sem build, sem dependências. A única ligação externa é a fonte Manrope via Google Fonts.

## Publicar no GitHub Pages

1. Criar o repositório e enviar estes ficheiros para a raiz (ou para `/docs`).
2. Settings → Pages → Source: "Deploy from a branch" → branch `main`, pasta `/ (root)`.
3. Para domínio próprio, adicionar um ficheiro `CNAME` com o domínio e apontar o DNS para o GitHub Pages.

## Por preencher (marcadores `{{…}}` no `index.html`)

- `{{testemunho de cliente 1..3}}` e `{{nome, localidade}}` — secção de prova social
- `{{foto do imóvel}}` — 4 cartões de imóveis (substituir o bloco `.photo` por `<img>`)

## Formulário (GoHighLevel)

O formulário envia um POST em JSON para o webhook do GoHighLevel (constante `WEBHOOK_URL` no `index.html`) com os campos `nome`, `telemovel`, `email`, `localidade`, `tipo`, `mensagem` e `origem`. O bloco de sucesso só aparece se o webhook responder com sucesso; caso contrário mostra uma mensagem de erro com o WhatsApp como alternativa.

## Links legais

"Política de privacidade" e "Termos e condições" no rodapé apontam para wise.pt. Substituir pelos URLs definitivos quando existirem.
