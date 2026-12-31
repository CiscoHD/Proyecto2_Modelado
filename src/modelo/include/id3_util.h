#ifndef ID3_UTIL_H
#define ID3_UTIL_H
#include <stdio.h>
#include <stdlib.h>
#include <glib.h>
#include <string.h>
#include <id3tag.h>

typedef struct {
  char *performer; //TPE1
  char *title;     //TIT2
  char *album;     //TALB
  char *year;      //TDRC
  char *genre;     //TCON
  char *track;     //TRCK
  char *path;
} Datos;


Datos* recuperar_datos(char *ruta_archivo);
GBytes* recuperar_marco_img(char *ruta_archivo, int tipo_imagen_buscado);

void liberar_datos(Datos *datos);

#endif
