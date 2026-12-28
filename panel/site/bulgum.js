bulgu(async () => {
  const HAT = "MARMARAY";
  const gunler = (await yukle("sehir")).gunler;
  const hat = (await yukle("hatlar")).find(h => h.k === HAT);
  const g = (await yukle("hat_detay"))[HAT].g;

  const secim = gunler.findIndex(x => x.gun === "2024-03-31");
  const onceki = secim - 7;
  const fark = g[onceki] - g[secim];
  const yuzde = Math.round((fark / g[onceki]) * 100);

  return {
    baslik: `Seçim pazarında ${hat.a} boşaldı`,
    metin: [
      `${hat.a} hattında ${tarih(gunler[onceki].gun)} pazar günü ${sayi(g[onceki])} yolculuk yapıldı.`,
      `Bir hafta sonra, ${tarih(gunler[secim].gun)} pazar günü ise yolculuk ${sayi(g[secim])} oldu: ${okunur(fark)} yolculuk, yüzde ${yuzde} kadar az. O gün Türkiye'de yerel seçim vardı. İnsanlar oy kullanmak için kendi mahallelerinde kaldığı için yolculuk azalmış olabilir.`,
    ],
    cubuk: {
      etiketler: gunler.map(x => tarih(x.gun)),
      veri: g,
      birim: "yolculuk",
      renk: g.map((n, i) => (i === secim ? RENK.karayolu : i === onceki ? RENK.rayli : "#c3cbe0")),
      aciklama: [["Seçim günü", RENK.karayolu], ["Bir önceki pazar", RENK.rayli], ["Diğer günler", "#c3cbe0"]],
    },
    not: `Ocak-Mart 2024, ${hat.a} ${hat.g}. Seçim tarihi: YSK, Mahalli İdareler Genel Seçimi.`,
  };
});