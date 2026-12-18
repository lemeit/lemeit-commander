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
        . "(design.lemeit.ar). Para cambiar el idioma, use F2.\n\n"
        . "GNU Midnight Commander es obra de sus \x01autores\x02AUTHORS\x03.\n\n"
        . "lemeit commander NO INCLUYE NINGÚN TIPO DE \x01GARANTÍA\x02Warranty\x03. Es software libre, y su "
        . "redistribución es bienvenida en los términos de la \x01Licencia Pública General de GNU (GPL)\x02Licencia GNU\x03, "
        . "de la que existe una \x01traducción no oficial al español\x02Licencia GNU (Español)\x03.\n\n",
    en => "This is the main help screen for \x08lemeit commander\x0b.\n\n"
        . "To learn more on how to use the interactive help facility just press \x01Enter\x02How to use help\x03.  "
        . "You may want to go directly to the help \x01contents\x02Contents\x03.\n\n"
        . "lemeit commander is an edition of \x08GNU Midnight Commander\x0b with the lemeit visual identity "
        . "(design.lemeit.ar). To change the language, press F2.\n\n"
        . "GNU Midnight Commander is written by its \x01authors\x02AUTHORS\x03.\n\n"
        . "lemeit commander comes with ABSOLUTELY NO \x01WARRANTY\x02Warranty\x03. This is free software, and you are "
        . "welcome to redistribute it under terms of \x01GNU General Public License\x02License\x03.\n\n",
);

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
my $marcado = join '', @partes;
die "No encontre la pantalla principal en $origen\n" if $marcado eq $ayuda;

open my $out, '>:raw', $destino or die "No puedo escribir $destino: $!\n";
print $out $marcado;
close $out;
