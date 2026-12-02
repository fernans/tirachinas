package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import com.greensock.TweenNano;
	
	public class Mancha extends MovieClip {
		
		public function Mancha() {
			// constructor code
			//stop();
			this.mensaje.alpha=0;
			this.scaleX=this.scaleY=0.35; //0.25;
			this.addEventListener(Event.ENTER_FRAME, frame);
		}
		
		public function frame(e:Event=null) {
			if (this.currentFrame==(this.totalFrames-8)) {
				// mostrar capa de texto
				TweenNano.to(this.mensaje,1,{alpha:1});
				//(root as proyector).splashCopy(this);
			} else if (this.currentFrame==this.totalFrames) {
				// detener al final
				this.removeEventListener(Event.ENTER_FRAME, frame);
				stop();
			}
		}

	}
	
}
