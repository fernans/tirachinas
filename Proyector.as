package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.display.StageDisplayState;
	import flash.display.StageScaleMode;
	import flash.display.StageAlign;
	import flash.display.Bitmap;
	import flash.display.BitmapData;
	import flash.net.Socket;
	import flash.net.ServerSocket;
	import flash.events.ServerSocketConnectEvent;
	import flash.events.ProgressEvent;
	import flash.system.Capabilities;
	import flash.ui.Mouse;
	import flash.display.BlendMode;
	import com.greensock.TweenNano;
	import flash.events.MouseEvent;
	import flash.geom.Point;
	import flash.net.URLLoader;
	import flash.net.URLRequest;
	import flash.net.URLVariables;
	import flash.net.URLLoaderDataFormat;
	import flash.net.URLRequestMethod;
	import flash.utils.Timer;
	import flash.events.TimerEvent;
	import flash.xml.XMLDocument;
	import flash.xml.XMLNode;
	import flash.events.IOErrorEvent;
	import flash.events.KeyboardEvent;
	import flash.ui.Keyboard;
	import flash.html.HTMLLoader;
    import flash.geom.Rectangle;
	
	//*
	import com.shanghaitimes.tweetr.*;
	import com.shanghaitimes.tweetr.events.*;
	import com.shanghaitimes.tweetr.Tweetr;
	import com.shanghaitimes.tweetr.events.TweetEvent;
	import com.shanghaitimes.tweetr.oauth.*;
	import com.shanghaitimes.tweetr.oauth.events.*;
	import com.shanghaitimes.tweetr.oauth.OAuth;
	import com.shanghaitimes.tweetr.oauth.events.OAuthEvent;


	//*/
	
	public class Proyector extends MovieClip {
		
		private var canvas:Bitmap=null;
		private var server:ServerSocket=null;
		private var device:Socket=null;
		private var lastMessage:String="";
		private var cursor:Point=new Point();
		private var estadoWait:Boolean=false;
		private var esperandoId:Number=-1;
		private var timerResponse:Timer=new Timer(1000);
		private var ServerURL:String=null; //"http://localhost/tirachinas/";
		private var maxNum:Number=-1;
		private var tweetScale:Number=100;
		private var tweetHashtag:String=null;
		private var testMessage:String=null;
		
		private var tweetr:Tweetr;
		private var oauth:OAuth;
		private var htmlLoader:HTMLLoader
		private var tweetId:Number;
		
		public function Proyector() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE, init);
		}
		
		public function init(e:Event=null) {
			removeEventListener(Event.ADDED_TO_STAGE, init);
			
			if (!flash.system.Capabilities.isDebugger) {
				flash.ui.Mouse.hide();
				stage.displayState=flash.display.StageDisplayState.FULL_SCREEN_INTERACTIVE;
			}
			stage.scaleMode=flash.display.StageScaleMode.NO_SCALE;
			stage.align=flash.display.StageAlign.TOP_LEFT;
			
			// Bitmaped canvas
			//canvas=new Bitmap(new BitmapData(stage.stageWidth,stage.stageHeight,false,0x000000),"auto",true);
			//this.addChild(canvas);
			
			stage.addEventListener(MouseEvent.MOUSE_DOWN, mouseDownMove);
			stage.addEventListener(MouseEvent.MOUSE_MOVE, mouseDownMove);
			stage.addEventListener(KeyboardEvent.KEY_DOWN, keyDown);
			
			server=new ServerSocket();
			server.addEventListener(ServerSocketConnectEvent.CONNECT, deviceConnect);
			server.bind(1234);
			server.listen();
			
			timerResponse.addEventListener(TimerEvent.TIMER, comprobarEstado);
			
			// config.xml (server URL)
			var l:URLLoader=new URLLoader();
			l.addEventListener(Event.COMPLETE, loadConfig);
			l.load(new URLRequest("config.xml"));
			
			// TWITTER
			tweetr = new Tweetr();
			oauth = new OAuth();
			
			tweetr.addEventListener(TweetEvent.COMPLETE, handleLoad);
            tweetr.addEventListener(TweetEvent.FAILED, handleFail);
			
			oauth.consumerKey = "XXX-XXX-XXX";  // api-key
			oauth.consumerSecret = "XXX-XXX-XXX";  // api-key
			oauth.callbackURL = "oob";
			oauth.pinlessAuth = true; 
			
			oauth.addEventListener(OAuthEvent.COMPLETE, handleOAuthEvent);
			oauth.addEventListener(OAuthEvent.ERROR, handleOAuthEvent);
			
			var rect:Rectangle = new Rectangle(50,50, 780, 500);
			htmlLoader = HTMLLoader.createRootWindow(true, null, true, rect);
			htmlLoader.addEventListener(Event.COMPLETE, loaderChange);
			oauth.htmlLoader = htmlLoader;
			oauth.getAuthorizationRequest();
		}
		
		private function loaderChange(e:Event) {
			if (htmlLoader.location=="https://api.twitter.com/oauth/authorize") {
				if (htmlLoader.window.document.getElementsByTagName('code')[0]) {
					var code:String=(htmlLoader.window.document.getElementsByTagName('code')[0].innerHTML);
					trace("PIN Code: "+code);
					oauth.requestAccessToken(code);
				} else {
					trace("DENIED");
					oauth.dispatchEvent(new OAuthEvent(OAuthEvent.ERROR));
				}
			}
		}
		
		private function handleOAuthEvent(event:OAuthEvent):void
		{
			if (event.type == OAuthEvent.COMPLETE)
			{
				tweetr.oAuth = oauth;
				// prints username, user id and the final tokens
				trace(oauth.toString());
			}
			else
			{
				trace("ERROR: "+event.text);
			}
			// removes the authentication window
			TweenNano.delayedCall(2,htmlLoader.stage.nativeWindow.close);
		}
		
		private function handleLoad(event:TweetEvent):void
		{
			//tweetId = StatusData(event.responseArray[0]).id;
		}
		private function handleFail(event:TweetEvent):void
		{
			trace("Tweeter Fail: "+event.info);
		}
		private function sendTweet(tweet:String):void
		{
			trace(oauth.username);
			if (oauth.userId!=null)	tweetr.updateStatus(tweet);
		}
		
		
		public function loadConfig(e:Event) {
			var l:URLLoader=e.target as URLLoader;
			if (l!=null) {
				var doc:XMLDocument=new XMLDocument(l.data);
				if (doc!=null) {
					var tag:XMLNode=doc.firstChild;
					while (tag!=null) {
						if (tag.localName!=null && tag.localName.toLocaleLowerCase()=="server") {
							if (tag.attributes.url!=null) ServerURL=tag.attributes.url;
							trace(ServerURL);
						}
						if (tag.localName!=null && tag.localName.toLocaleLowerCase()=="tweets") {
							if (!isNaN(Number(tag.attributes.max))) maxNum=Number(tag.attributes.max);
							trace(maxNum);
							if (!isNaN(Number(tag.attributes.scale))) this.tweetScale=Number(tag.attributes.scale);
							if (tag.attributes.hashtag!=null) this.tweetHashtag=tag.attributes.hashtag;
						}
						if (tag.localName!=null && tag.localName.toLocaleLowerCase()=="test") {
							if (tag.attributes.mensaje!=null) this.testMessage=tag.attributes.mensaje;
						}
						tag=tag.nextSibling;
					}
				}
			} else trace ("error url loader <-> e.target");
		}
			
		
		public function deviceConnect(e:ServerSocketConnectEvent):void {
			trace("CLIENT CONNECTED");
			device = e.socket; // You can now read and write data from the socket instance
			device.addEventListener( ProgressEvent.SOCKET_DATA, dataReceived ); 
			device.addEventListener( Event.CLOSE, clientDisconnect );
			this.estadoWait=false; // esperando mensaje
			lastMessage="";
		}
		
		public function clientDisconnect(e:Event=null) {
			trace("CLIENT DISCONNECTED");
			device.removeEventListener( ProgressEvent.SOCKET_DATA, dataReceived ); 
			device.removeEventListener( Event.CLOSE, clientDisconnect );
			device=null;
		}
		
		public function dataReceived(e:ProgressEvent=null) {
			while(device.bytesAvailable>0) {
				var temp:String=device.readMultiByte(1,"none");
				if (this.estadoWait) { // esperando disparo
					if (temp.charCodeAt()==13) {
						trace("LANZANDO: "+lastMessage);
						lanzamiento(lastMessage);
					} else {
						// cualquier otro codigo para "Cancelar el lanzamiento"
						trace("lanzamiento cancelado");
					}
					// volver al modo recibir mensaje
					lastMessage="";
					this.estadoWait=false;
					if (device.connected) {
						device.writeMultiByte("M","none");
						device.flush();
					}
				} else { // recibiendo mensaje
					if (temp.charCodeAt()!=13) {
						lastMessage+=temp;
					} else {
						trace("RECIBIDO MENSAJE: "+lastMessage);
						if (ServerURL!=null) {
							// agregar a bbdd
							var urlLoader:URLLoader = new URLLoader();
							var req:URLRequest = new URLRequest(ServerURL+"addMensaje.php");
							var requestVars:URLVariables = new URLVariables();
							requestVars.mensaje = lastMessage; //your scroe here
							req.data = requestVars;
							req.method = URLRequestMethod.POST;
							urlLoader.addEventListener(Event.COMPLETE, getMensajeId);
							urlLoader.addEventListener(IOErrorEvent.IO_ERROR, noServer);
							urlLoader.load(req);
						} else {
							// no conex to bbdd
							// aceptar todo inmediatamente
							comunicarAceptado();
						}
						// vaciar buffer
						while (device.bytesAvailable) device.readByte();
						this.estadoWait=true;
					}
				}
			}
		}
		public function getMensajeId(e:Event) {
			esperandoId=Number((e.target as URLLoader).data);
			trace("Mensaje insertado con ID: "+esperandoId);
			// cambio a modo esperar aceptacion
			timerResponse.reset();
			timerResponse.start();
		}
		
		public function noServer(e:Event) {
			// no se ha podido comunicar
			// pasar a modo -sin conexion-
			trace("no server");
			ServerURL=null;
			esperandoId=1000;
				// no esperar (aceptar inmediatamente)
				timerResponse.stop();
				comunicarAceptado();
		}
		
		public function comprobarEstado(e:Event=null) {
			trace("comprobarEstado");
			if (estadoWait) {
				if (esperandoId>0) {
					var estadoLoader:URLLoader=new URLLoader();
					var estadoReq:URLRequest=new URLRequest(ServerURL+"estado.php");
					var estarVars:URLVariables=new URLVariables();
					estarVars.id=esperandoId;
					estadoReq.data=estarVars;
					estadoReq.method=URLRequestMethod.POST;
					estadoLoader.addEventListener(Event.COMPLETE, getEstado);
					estadoLoader.addEventListener(IOErrorEvent.IO_ERROR, noServer);
					estadoLoader.load(estadoReq);
				} else {
					estadoWait=false;
					timerResponse.stop();
				}
			} else {
				// detener timer
				timerResponse.stop();
			}
		}
		
		public function getEstado(e:Event) {
			var estado:String=((e.target as URLLoader).data);
			var completado:Boolean=false;
			trace("estado de "+esperandoId+" = "+estado);
			if (estado.toLocaleUpperCase()=="VISTO") {
				// aceptado
				comunicarAceptado();
				completado=true; // fin de esperar/comprobar
			} else if (estado.toLocaleUpperCase()!="NUEVO") {
				// rechazado/eliminado
				comunicarRechazado();
				completado=true; // fin de esperar/comprobar
			}
			if (completado) {
				// fin de esperar/comprobar
				timerResponse.stop();
				esperandoId=-1;
			}
		}
		
		public function comunicarAceptado() {
			if (device.connected) {
				//device.writeByte(String("1").charCodeAt());
				device.writeMultiByte("Y","none");
				device.flush();
				trace("ACEPTADO");
			}
		}
		public function comunicarRechazado() {
			if (device.connected) {
				//device.writeByte(String("0").charCodeAt());
				device.writeMultiByte("N","none");
				device.flush();
				trace("RECHAZADO");
			}
		}
		
		public function mouseDownMove(e:MouseEvent=null) {
			if (e.buttonDown) {
				cursor.x=e.stageX;
				cursor.y=e.stageY;
				trace(cursor.x+","+cursor.y);
			}
		}
		
		public function lanzamiento(frase:String=null) {
			// añadir hashtag
			if (this.tweetHashtag!=null) {
				if (frase.length>=(140-this.tweetHashtag.length)) {
					frase=frase.substr(0,140-this.tweetHashtag.length);
				}
				frase=frase+this.tweetHashtag;
			}
			// comprobar MUCHOS tweets en pantalla
			if (maxNum>0 && this.numChildren>=maxNum) {
				this.removeChildAt(0);
			}
			
			var m:Mancha;
			m=new Mancha1();
			/*
			switch (Math.floor(Math.random()*4)+1) {
				case 1:
					m=new Mancha1();
				break;
				case 2:
					m=new Mancha2();
				break;
				case 3:
					m=new Mancha3();
				break;
				default:
				case 4:
					m=new Mancha4();
				break;
			}
			//*/
			m.x=stage.stageWidth/2;
			m.y=stage.stageHeight/2;
			m.mensaje.text=frase.toLocaleUpperCase();
			m.mensaje.visible=true;
			//m.blendMode=BlendMode.ADD; //.LAYER; //.ADD .LIGHTEN;
			m.blendMode=BlendMode.LAYER;
			//m.transform.colorTransform=new ColorTransform(Math.random(),Math.random(),Math.random());
			var si:Number=(m.scaleX*(this.tweetScale/100))*((Math.random()*0.5)+0.75);
			//m.alpha=0;
			m.scaleX=m.scaleY=1;
			//m.scaleX*=si; m.scaleY*=si;
			//m.rotation=(Math.random()*30)-15;
			//m.cacheAsBitmap=true;
			this.addChild(m);
			//var sonido:Sound=new Disparo();
			//sonido.play();
			var posfin:Point=cursor.clone();
			posfin.x=Math.max(posfin.x,(si*m.width/4));
			posfin.x=Math.min(posfin.x,stage.stageWidth-(si*m.width/4));
			posfin.y=Math.max(posfin.y,(si*m.height/4));
			posfin.y=Math.min(posfin.y,stage.stageHeight-(si*m.height/4));
			TweenNano.to(m,0.5,{x:posfin.x, y:posfin.y, scaleX:si, scaleY:si}); //   , alpha:1, onComplete:splash, onCompleteParams:[m]});
			sendTweet(frase.toLocaleUpperCase());
		}
		
		public function keyDown(e:KeyboardEvent) {
			if (e.keyCode==Keyboard.BACKSPACE) {
				this.removeChildren();
			}
			if (e.keyCode==Keyboard.ENTER) {
				if (this.testMessage!=null) this.lanzamiento(this.testMessage);
				// var superfrase:String="1234567890123456789012345678901234567890123456879a"; //  50
				// superfrase=superfrase+"1234567890123456789012345678901234567890123456879b"; // 100
				// superfrase=superfrase+"123456789c123456789d123456789e123456789f123456879g"; // 150
				// this.lanzamiento(superfrase);
			}
		}
		
		public function splash(m:Mancha) {
			//m.play();
			//m.mensaje.visible=true;
			/*
			var splash:Sound=new Sound();
			switch(Math.floor(Math.random()*5)+1) {
				case 1:
					splash=new Splash1();
				break;
				case 2:
					splash=new Splash2();
				break;
				case 3:
					splash=new Splash3();
				break;
				case 4:
					splash=new Splash4();
				default:
				case 5:
					splash=new Splash5();
				break;
			}
			splash.play();
			//*/
			splashCopy(m);
		}
		
		public function splashCopy(m:Mancha) {
			canvas.bitmapData.draw(m,m.transform.matrix,m.transform.colorTransform,BlendMode.LAYER,null,true);
			this.removeChild(m);
		}
		
		
		
	}
	
}
