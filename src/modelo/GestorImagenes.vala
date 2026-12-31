using GLib;
using Gtk;
using Gdk;

namespace Bdm {
	public class GestorImagenes {

		private const int TIPO_PORTADA_FRONTAL = 0x03;
		private const int TIPO_PERFORMER       = 0x08;
		
		private HashTable<int, Texture> portadas_album;
		private HashTable<int, Texture> imagenes_performer;
		private GenericSet<int> albums_sin_portada;
		private GenericSet<int> performers_sin_imagen;

		private static GestorImagenes instancia;

		private GestorImagenes() {
			portadas_album        = new HashTable<int, Texture>(direct_hash, direct_equal);
			imagenes_performer    = new HashTable<int, Texture>(direct_hash, direct_equal);
			albums_sin_portada    = new GenericSet<int>(direct_hash, direct_equal);
			performers_sin_imagen = new GenericSet<int>(direct_hash, direct_equal);
		}

		public static GestorImagenes get_instancia() {
			if(instancia == null)
				instancia = new GestorImagenes();
			return instancia;
		}

		public Texture? get_portada_album(Album album, string? ruta_archivo = null) {
			if(album.id == null)
				return null;

			if(portadas_album.contains(album.id))
				return portadas_album.get(album.id);

			if(albums_sin_portada.contains(album.id))
				return null;

			string ruta_conocida = ruta_archivo ?? Dao.get_instancia().obtener_ruta_por_album(album);

			Bytes? img_bytes = Id3.recuperar_marco_img(ruta_conocida, TIPO_PORTADA_FRONTAL);
			if(img_bytes == null) {
				albums_sin_portada.add(album.id);
				return null;
			}
			
			Texture? portada = null;
			try {
				portada = Texture.from_bytes(img_bytes);
			} catch(Error e) {
				stderr.printf("No se pudo obtener imagen de '%s': %s\n", ruta_conocida, e.message);
			}

			if(portada != null) 
				portadas_album.insert(album.id, portada);
			else 
				albums_sin_portada.add(album.id);

			return portada;
		}
		
		public Texture? get_imagen_performer(Performer perf) {
			if(perf.id_performer == null)
				return null;
			
			int id = perf.id_performer;

			if(imagenes_performer.contains(id))
				return imagenes_performer.get(id);

			if(performers_sin_imagen.contains(id))
			   return null;

			string? ruta_conocida = Dao.get_instancia().obtener_ruta_por_performer(perf);

			Bytes? img_bytes = Id3.recuperar_marco_img(ruta_conocida, TIPO_PERFORMER);
			if(img_bytes == null)
				return null;

			Texture? portada = null;
			try {
				portada = Texture.from_bytes(img_bytes);
			} catch(Error e) {
				stderr.printf("No se pudo obtener imagen de '%s': %s\n", ruta_conocida, e.message);
			}

			if(portada != null)
				imagenes_performer.insert(id, portada);
			else
				performers_sin_imagen.add(id);
			
			return portada;
		}
		
	}
}
