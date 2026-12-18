#!/usr/bin/perl
# lemeit commander: genera la ayuda (F1) con la identidad de lemeit a partir de
# la ayuda original de GNU Midnight Commander (GPL-3+), manteniendo los creditos.
# Uso: perl marca-ayuda.pl es|en ORIGEN DESTINO
use strict;
use warnings;

my ($idioma, $origen, $destino) = @ARGV;
die "Uso: $0 es|en ORIGEN DESTINO\n" unless $destino && $idioma =~ /^(es|en)$/;

open my $in, '<:raw', $origen or die "No puedo leer $origen: $!\n";
local $/;
my $ayuda = <$in>;
close $in;

# Logo "lemeit" con caracteres de linea (\x05..\x06 = modo grafico, \x07 = version de MC).
my @logo = (
    'x                    .  x ',
    'x   lqk  lqwqk  lqk     tq',
    'x   tqj  x x x  tqj  x  x ',
    'x   x    x x x  x    x  x ',
    'mq  mqq  v v v  mqq  v  mq',
);
my $logo = join('', map { " \x05$_\x06\n" } @logo)
    . "     \x05qqqqqqqqq\x06 \x08commander\x0b \x05q\x06 MC \x07\n";

my %texto = (
    es => "Esta es la pantalla principal de ayuda de \x08lemeit commander\x0b.\n\n"
        . "Puede pulsar la tecla \x01«Intro»\x02How to use help\x03 para aprender a navegar por el sistema de ayuda, "
        . "o acceder directamente a los \x01contenidos\x02Contents\x03.\n\n"
        . "lemeit commander es una edición de \x08GNU Midnight Commander\x0b con la identidad visual de lemeit "
        . "(design.lemeit.ar). Para cambiar el idioma o el tema claro u oscuro, use F2.\n\n"
        . "Qué aporta lemeit y links: \x01Acerca de lemeit commander\x02Acerca de lemeit\x03.\n\n"
        . "GNU Midnight Commander es obra de sus \x01autores\x02AUTHORS\x03.\n\n"
        . "lemeit commander NO INCLUYE NINGÚN TIPO DE \x01GARANTÍA\x02Warranty\x03. Es software libre, y su "
        . "redistribución es bienvenida en los términos de la \x01Licencia Pública General de GNU (GPL)\x02Licencia GNU\x03, "
        . "de la que existe una \x01traducción no oficial al español\x02Licencia GNU (Español)\x03.\n\n",
    en => "This is the main help screen for \x08lemeit commander\x0b.\n\n"
        . "To learn more on how to use the interactive help facility just press \x01Enter\x02How to use help\x03.  "
        . "You may want to go directly to the help \x01contents\x02Contents\x03.\n\n"
        . "lemeit commander is an edition of \x08GNU Midnight Commander\x0b with the lemeit visual identity "
        . "(design.lemeit.ar). To change the language or the light/dark theme, press F2.\n\n"
        . "What lemeit adds, and links: \x01About lemeit commander\x02Acerca de lemeit\x03.\n\n"
        . "GNU Midnight Commander is written by its \x01authors\x02AUTHORS\x03.\n\n"
        . "lemeit commander comes with ABSOLUTELY NO \x01WARRANTY\x02Warranty\x03. This is free software, and you are "
        . "welcome to redistribute it under terms of \x01GNU General Public License\x02License\x03.\n\n",
);

# Nodo "Acerca de lemeit": aporte de lemeit, links y creditos.
my %acerca = (
    es => "\x04[Acerca de lemeit]\n\x08Acerca de lemeit commander\x0b\n\n"
        . "\x08lemeit commander\x0b __VERSION__ es una edición de GNU Midnight Commander "
        . "con la identidad visual de lemeit. No modifica el programa: le agrega\n\n"
        . "- Skins de 24 bits clara y oscura con la paleta de design.lemeit.ar.\n"
        . "- Cambio de tema (☀ claro / ☾ oscuro) e idioma desde el menú F2.\n"
        . "- Esta ayuda con el logo y los textos de lemeit commander.\n"
        . "- Lanzador lmc, instalador para Windows y paquete para Debian.\n\n"
        . "\x08Links\x0b\n\n"
        . "  Código y descargas   https://github.com/lemeit/lemeit-commander\n"
        . "  Sistema de diseño    https://design.lemeit.ar\n"
        . "  Profe Lamaita        https://profe.lemeit.ar\n"
        . "  Documentación        https://wiki.lemeit.ar\n\n"
        . "\x08Créditos\x0b\n\n"
        . "GNU Midnight Commander es obra de sus \x01autores\x02AUTHORS\x03 y se distribuye bajo la "
        . "\x01Licencia Pública General de GNU\x02Licencia GNU\x03. "
        . "lemeit commander es software libre bajo la misma licencia (GPL-3.0 o posterior). "
        . "Hecho por Luciano Lamaita (lemeit).\n\n",
    en => "\x04[Acerca de lemeit]\n\x08About lemeit commander\x0b\n\n"
        . "\x08lemeit commander\x0b __VERSION__ is an edition of GNU Midnight Commander "
        . "with the lemeit visual identity. It does not modify the program; it adds\n\n"
        . "- 24-bit light and dark skins with the design.lemeit.ar palette.\n"
        . "- Theme (☀ light / ☾ dark) and language switching from the F2 menu.\n"
        . "- This help with the lemeit commander logo and texts.\n"
        . "- The lmc launcher, a Windows installer and a Debian package.\n\n"
        . "\x08Links\x0b\n\n"
        . "  Code and downloads   https://github.com/lemeit/lemeit-commander\n"
        . "  Design system        https://design.lemeit.ar\n"
        . "  Profe Lamaita        https://profe.lemeit.ar\n"
        . "  Documentation        https://wiki.lemeit.ar\n\n"
        . "\x08Credits\x0b\n\n"
        . "GNU Midnight Commander is written by its \x01authors\x02AUTHORS\x03 and released under the "
        . "\x01GNU General Public License\x02License\x03. "
        . "lemeit commander is free software under the same license (GPL-3.0 or later). "
        . "Made by Luciano Lamaita (lemeit).\n\n",
);
my $version = $ENV{LEMEIT_VERSION} // '';

# Nodos que hablan del proyecto original o de la licencia: no se tocan.
my %intacto = map { $_ => 1 } ('AUTHORS', 'AVAILABILITY', 'BUGS', 'TRANSLATION', 'SEE ALSO',
    'License', 'Licencia GNU', 'Licencia GNU (Español)', 'Warranty');

# El archivo es una serie de nodos que empiezan con \x04[Nombre].
my @partes = split /(?=\x04\[)/, $ayuda;
for my $p (@partes) {
    my ($nodo) = $p =~ /^\x04\[([^\]]+)\]/;
    next unless defined $nodo;
    if ($nodo eq 'main') {
        $p = "\x04[main]\n" . $logo . "\n" . $texto{$idioma};
    } elsif (!$intacto{$nodo}) {
        $p =~ s/"Midnight Commander" \(Comandante de Medianoche\)/lemeit commander/g;
        $p =~ s/(?:GNU )?Midnight Commander/lemeit commander/g;
    }
}
(my $nodo_acerca = $acerca{$idioma}) =~ s/__VERSION__ ?/$version ? "$version " : ""/e;
my $marcado = join '', @partes, $nodo_acerca;
die "No encontre la pantalla principal en $origen\n" if $marcado eq $ayuda;

open my $out, '>:raw', $destino or die "No puedo escribir $destino: $!\n";
print $out $marcado;
close $out;
