package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.events.IOErrorEvent;
	import flash.events.ProgressEvent;
	import flash.net.SharedObject;
	import flash.net.Socket;
	import com.greensock.TweenNano;
	import flash.ui.Keyboard;
	import flash.events.KeyboardEvent;
	import flash.text.TextField;
	import flash.desktop.NativeApplication;
	import flash.desktop.SystemIdleMode;
	import flash.display.StageOrientation;
	import flash.display.StageAlign;
	import flash.display.StageDisplayState;
	import flash.display.StageScaleMode;
	import flash.events.StageOrientationEvent;
	import flash.utils.Timer;
	import flash.events.TimerEvent;
	import flash.media.Microphone;
	import flash.events.SampleDataEvent;
	import flash.events.SoftKeyboardEvent;
	import flash.media.Sound;
	
	
	public class Tirachinas extends MovieClip {
		
		private var estado:Number=0;
		
		private const ESTADO_INIT:Number=1;
		private const ESTADO_ESPERA:Number=2;
		private const ESTADO_TEXTO:Number=3;
		private const ESTADO_TEXTO_W:Number=4;
		private const ESTADO_CONFIRMAR:Number=5;
		private const ESTADO_RECHAZADO:Number=6;
		private const ESTADO_APUNTAR:Number=7;
		private const ESTADO_DISPARO:Number=8;
		
		private var so:SharedObject=null;
		private var server:String="localhost";
		private var port:Number=1234;
		private var socket:Socket;
		private var mensaje:String="";
		
		private var inactivityTimer:Timer=new Timer(1*60*1000);
		
		private var mic:Microphone=Microphone.getMicrophone();
		private var micValue:Number=0;
		private var s:Sound=null;
		
		public function Tirachinas() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE,init);
		}
		
		public function init(e:Event=null) {
			removeEventListener(Event.ADDED_TO_STAGE,init);
			//stage.scaleMode = StageScaleMode.NO_BORDER;
			stage.align=""; //StageAlign.TOP;
			stage.displayState=StageDisplayState.FULL_SCREEN_INTERACTIVE;
			NativeApplication.nativeApplication.systemIdleMode = SystemIdleMode.KEEP_AWAKE;
			stage.autoOrients=false;
			//stage.addEventListener(StageOrientationEvent.ORIENTATION_CHANGE, onOrientChange);
			
			inactivityTimer.start();
			inactivityTimer.addEventListener(TimerEvent.TIMER, timerReset);
			stage.addEventListener(KeyboardEvent.KEY_DOWN, timerActivity);
			stage.addEventListener(KeyboardEvent.KEY_UP, timerActivity);
			stage.addEventListener(MouseEvent.MOUSE_DOWN, timerActivity);
			stage.addEventListener(MouseEvent.MOUSE_UP, timerActivity);
			stage.addEventListener(MouseEvent.MOUSE_MOVE, timerActivity);
			
			iniciarMicroAudio();
			
			stage.addEventListener(Event.ACTIVATE, iniciarMicroAudio);
			stage.addEventListener(Event.DEACTIVATE, detenerMicroAudio);
			
			cambiarEstado(ESTADO_INIT);
		}
		
		public function iniciarMicroAudio(e:Event=null) {
			if (s==null) s=new Sound();
			mic.addEventListener(SampleDataEvent.SAMPLE_DATA, micro);
			s.addEventListener(SampleDataEvent.SAMPLE_DATA, sonido);
			s.play();
		}
		
		public function detenerMicroAudio(e:Event=null) {
			mic.removeEventListener(SampleDataEvent.SAMPLE_DATA, micro);
			s.removeEventListener(SampleDataEvent.SAMPLE_DATA, sonido);
			s=null;
		}
		
		private var estadoNum:Number=0;
		public function micro(e:SampleDataEvent=null) {
			while (e.data.bytesAvailable) {
				micValue=Math.abs(e.data.readFloat())+(micValue*0.75);
				var prev:Number=estadoNum;
				if (micValue<0.1) estadoNum--;
				if (micValue>0.5) estadoNum++;
				if (estadoNum>500) estadoNum=500;
				if (estadoNum<-500) estadoNum=-500;
				var cambio:Boolean=((estadoNum*prev)<=0);
				if ((estado==this.ESTADO_APUNTAR) && (cambio && micValue<0.1)) {
					onDisparar(); // terminar apuntar
				}
				if ((estado==this.ESTADO_TEXTO || estado==this.ESTADO_TEXTO_W) && (cambio && micValue>0.5)) {
					onMensaje(); // iniciar apuntar
				}
			}
			//trace(micValue);
		}
		
		public function updateValues(e:Event=null) {
			if (estado==this.ESTADO_INIT) inputSound.text=Math.abs(value).toFixed(6);
			if (estado==this.ESTADO_INIT) inputMicro.text=Math.abs(micValue).toFixed(6);
			if (estado==this.ESTADO_INIT) showMicro.visible=(estadoNum>0);
		}
		
		var phase:Number=0;
		var frec:Number=44100;
		var volume:Number=10;
		var value:Number=0;
		public function sonido(e:SampleDataEvent=null) {
			if (s!=null) {
				for (var i:int=0;i<(1024*2);i++)
				{
					value=Math.sin(((frec/44100)*phase)*Math.PI/180)*volume;
					e.data.writeFloat(value);
					e.data.writeFloat(value);
					phase++;
					if (phase>=360) phase=0;
				}
			} // else no alimentar, y el sonido se detendrá
		}
		
		public function timerReset(e:Event=null) {
			if (estado!=ESTADO_INIT) cambiarEstado(ESTADO_ESPERA);
			timerActivity(null); // reset time
		}
		
		public function timerActivity(e:Event=null) {
			inactivityTimer.stop();
			inactivityTimer.reset();
			inactivityTimer.start();
		}
		
		public function onOrientChange(e:StageOrientationEvent=null) {
			if (estado==this.ESTADO_TEXTO || estado==this.ESTADO_TEXTO_W) {
				// ajustar layout
				if (e.afterOrientation==StageOrientation.ROTATED_LEFT || e.afterOrientation==StageOrientation.ROTATED_RIGHT) {
					// horizontal (landscape)
					cambiarEstado(this.ESTADO_TEXTO_W);
				} else {
					// vertical (portrait) // default
					cambiarEstado(this.ESTADO_TEXTO);
				}
			}
		}
		
		public function cambiarEstado(e:Number) {
			if (salirEstado(estado, e)) {
				var prevestado:Number=estado;
				estado=e;
				gotoAndStop(estado);
				entrarEstado(estado, prevestado);
			}
		}
		
		public function scrollUp(e:Event=null) {
			//this.y=-140;
		}
		public function scrollDown(e:Event=null) {
			//this.y=0;
		}
		
		public function entrarEstado(e:Number, anterior:Number=NaN):Boolean {
			switch (e) {
				case ESTADO_INIT:
					so=SharedObject.getLocal("tirachinas","/");					
					if (so.data.server!=null) server=so.data.server;
					servidor.text=server;
					stage.focus=null;
					servidor.addEventListener(SoftKeyboardEvent.SOFT_KEYBOARD_ACTIVATE, scrollUp );
					servidor.addEventListener(SoftKeyboardEvent.SOFT_KEYBOARD_DEACTIVATE, scrollDown );
					servidor.needsSoftKeyboard=true;
					servidor.requestSoftKeyboard();
					//this.y=0; this.x=50;
					//conectar.caption.text="Conectar";
					conectar.addEventListener(MouseEvent.CLICK, onConectarClick);
					stage.addEventListener(Event.ENTER_FRAME, updateValues);
				break;
				case ESTADO_ESPERA:
					botonStart.addEventListener(MouseEvent.CLICK, onEsperaClick);
				break;
				case ESTADO_TEXTO:
				case ESTADO_TEXTO_W:
					inputMensaje.maxChars=120;
					inputMensaje.text="";
					inputMensaje.addEventListener(KeyboardEvent.KEY_DOWN, onTecla);
					//inputMensaje.addEventListener(SoftKeyboardEvent.SOFT_KEYBOARD_ACTIVATE, scrollUp );
					//inputMensaje.addEventListener(SoftKeyboardEvent.SOFT_KEYBOARD_DEACTIVATE, scrollDown );  
					inputMensaje.needsSoftKeyboard=true;
					inputMensaje.requestSoftKeyboard();
					stage.focus=inputMensaje;
					stage.autoOrients=true;
					apuntar.addEventListener(MouseEvent.CLICK,onMensaje);
					cancelar.addEventListener(MouseEvent.CLICK, onCancelarTexto);
					//if (anterior!=ESTADO_TEXTO && anterior!=ESTADO_TEXTO_W) {
					//	stage.dispatchEvent(new StageOrientationEvent(StageOrientationEvent.ORIENTATION_CHANGE,false,false,stage.orientation,stage.orientation));
					//}
				break;
				case ESTADO_CONFIRMAR:
					if (socket!=null && socket.connected) {
						trace("mensaje: "+mensaje);
						socket.writeMultiByte(mensaje,"none");
						socket.writeByte(13);
						socket.flush();
						//socket.addEventListener(ProgressEvent.SOCKET_DATA, dataReceived );
					}
				break;
				case ESTADO_RECHAZADO:
					// mostrar brevemente el cartel... y volver
					TweenNano.delayedCall(2,finDisparo);
				break;
				case ESTADO_APUNTAR:
					//inputMensaje.text=mensaje;
					disparar.addEventListener(MouseEvent.CLICK, onDisparar);
					cancelar.addEventListener(MouseEvent.CLICK, onCancelar);
				break;
				case ESTADO_DISPARO:
					// enviar mesaje
					if (socket!=null && socket.connected) {
						trace("mensaje: "+mensaje);
						//socket.writeUTFBytes(mensaje);
						socket.writeByte(13);
						socket.flush();
						TweenNano.delayedCall(2,finDisparo);
					}
				break;
				default:
				break;
			}
			return true; // se ha cambiado de estado correctamente
		}
		
		public function salirEstado(e:Number, nuevo:Number=NaN):Boolean {
			switch (e) {
				case ESTADO_INIT:
					stage.removeEventListener(Event.ENTER_FRAME, updateValues);
					conectar.removeEventListener(MouseEvent.CLICK, onConectarClick);
					stage.focus=null;
					servidor.removeEventListener(SoftKeyboardEvent.SOFT_KEYBOARD_ACTIVATE, scrollUp );
					servidor.removeEventListener(SoftKeyboardEvent.SOFT_KEYBOARD_DEACTIVATE, scrollDown );
					dimishAlert();
				break;
				case ESTADO_ESPERA:
					botonStart.removeEventListener(MouseEvent.CLICK, onEsperaClick);
				break;
				case ESTADO_TEXTO:
				case ESTADO_TEXTO_W:
					inputMensaje.removeEventListener(KeyboardEvent.KEY_DOWN, onTecla);
					apuntar.removeEventListener(MouseEvent.CLICK,onMensaje);
					cancelar.removeEventListener(MouseEvent.CLICK, onCancelarTexto);
					//if (isNaN(nuevo) || (nuevo!=ESTADO_TEXTO && nuevo!=ESTADO_TEXTO_W)) { 
					//	stage.autoOrients=false;
					//	stage.setOrientation(StageOrientation.DEFAULT);
					//	stage.focus=null;
					//	inputMensaje.removeEventListener(SoftKeyboardEvent.SOFT_KEYBOARD_ACTIVATE, scrollUp );
					//	inputMensaje.removeEventListener(SoftKeyboardEvent.SOFT_KEYBOARD_DEACTIVATE, scrollDown );
					//}
				break;
				case ESTADO_CONFIRMAR:
					//socket.removeEventListener(ProgressEvent.SOCKET_DATA, dataReceived );
				break;
				case ESTADO_APUNTAR:
					disparar.removeEventListener(MouseEvent.CLICK, onDisparar);
					cancelar.removeEventListener(MouseEvent.CLICK, onCancelar);
				break;
				case ESTADO_DISPARO:
				break;
				default:
				break;
			}
			return true; // se ha salido del estado correctamente
		}
		
		// INIT
		
		public function onConectarClick(e:Event=null) {
			server=servidor.text
			so.data.server=server;
			so.flush();
			//conectar.caption.text="Conectando...";
			socket=new Socket();
			socket.addEventListener(Event.CONNECT, onConnect);
			socket.addEventListener(Event.CLOSE, onClose);
			socket.addEventListener(IOErrorEvent.IO_ERROR, onError);
			dimishAlert();
			socket.connect(server,port);
		}
		
		function onConnect(e:Event):void {
			//socket.writeUTFBytes("holaminino\n");
			//socket.writeByte(13);
			//socket.flush();
			socket.addEventListener(ProgressEvent.SOCKET_DATA, dataReceived );
			cambiarEstado(this.ESTADO_ESPERA);
		}
		
		function onClose(e:Event):void {
			// Security error is thrown if this line is excluded
			socket.close();
			socket.removeEventListener(Event.CONNECT, onConnect);
			socket.removeEventListener(Event.CLOSE, onClose);
			socket.removeEventListener(IOErrorEvent.IO_ERROR, onError);
			cambiarEstado(this.ESTADO_INIT);
		}
		
		function onError(e:IOErrorEvent):void {
			trace("IO Error: "+e);
			if (socket.connected) {
				socket.close();
			}
			cambiarEstado(this.ESTADO_INIT);
			alertErrorConnect.visible=true;
			TweenNano.delayedCall(3,dimishAlert);
		}
		
		function dataReceived(e:ProgressEvent=null) {
			trace("dataReceived");
			if (socket.bytesAvailable>0) {
				//if (this.estado==this.ESTADO_CONFIRMAR) {
					var temp:String=socket.readMultiByte(1,"none");
					trace("recibido: "+temp);
					if (temp.charCodeAt()==String("Y").charCodeAt()) { // aceptado
						this.cambiarEstado(this.ESTADO_APUNTAR);
					} else if (temp.charAt()==String("N").charAt()) { // rechazado
						this.cambiarEstado(this.ESTADO_RECHAZADO);
					//} else if (temp.charAt()==String("M").charAt()) { // esperando mensaje
					//	this.cambiarEstado(this.ESTADO_TEXTO);
					}
				//}
			}
			// si no lo esperaba, o hay de más... vaciar.
			//while(socket.bytesAvailable>0) socket.readByte();
		}
		
		function dimishAlert() {
			if (alertErrorConnect!=null) alertErrorConnect.visible=false;
		}
		
		// ESPERA
		
		function onEsperaClick(e:Event=null) {
			cambiarEstado(this.ESTADO_TEXTO);
		}
		
		// TEXTO
		
		function onTecla(e:KeyboardEvent=null) {
			if (e.keyCode==Keyboard.ENTER) {
				onMensaje();
			}
		}
		
		function onCancelarTexto(e:Event=null) {
			inputMensaje.text="";
		}
		
		function onMensaje(e:Event=null) { // mensaje introducido... apuntar
			mensaje=inputMensaje.text;
			// enviar mensaje y esperar confirmacion
			cambiarEstado(this.ESTADO_CONFIRMAR);
			//cambiarEstado(this.ESTADO_APUNTAR);
		}
		
		// APUNTAR
		
		function onDisparar(e:Event=null) {  // posicion apuntada... disparar
			cambiarEstado(this.ESTADO_DISPARO);
		}
		
		function onCancelar(e:Event=null) { // cancelar mensaje... volver a teclear
			// informar de la cancelacion
			if (socket!=null && socket.connected) {
				socket.writeByte(27);  // ESC o cualquier cosa distinta de 13
				socket.flush();
			}
			cambiarEstado(this.ESTADO_TEXTO);
		}
		
		// DISPARO
		function finDisparo() {
			cambiarEstado(this.ESTADO_ESPERA);	// volver a ESPERA (opc. a teclado)
		}
		
	}
	
}
