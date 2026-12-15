import * as T from 'three';
export function createCamera(){
 const camera=new T.PerspectiveCamera(48,innerWidth/innerHeight,.1,100);camera.position.set(0,7.5,11);
 const target=new T.Vector3(0,1,2),pan=new T.Vector2();let cooking=false,cinematic=false,zoom=1;
 function enter(){cooking=true;pan.set(0,0);zoom=1}
 function leave(){cooking=false}
 function focusDoor(active){cinematic=active}
 function scale(d){zoom=T.MathUtils.clamp(zoom+d,.75,1.5)}
 function update(dt,pos,input){const a=1-Math.exp(-dt*5);
 if(cooking&&!cinematic){pan.addScaledVector(input,dt*.8);pan.clamp(new T.Vector2(-.8,-.55),new T.Vector2(.8,.55))}
 const look=cinematic?new T.Vector3(7.7,1.4,8.3):cooking?new T.Vector3(pan.x,1.4,-2+pan.y):pos.clone().add(new T.Vector3(0,1,0));
 const eye=cinematic?new T.Vector3(3.4,5.3,3.3):cooking?new T.Vector3(pan.x,12/zoom,-1.99+pan.y):pos.clone().add(new T.Vector3(0,7.5,9));
 camera.position.lerp(eye,a);target.lerp(look,a);const fov=T.MathUtils.lerp(camera.fov,cinematic?56:cooking?36:48,a);if(Math.abs(fov-camera.fov)>.001){camera.fov=fov;camera.updateProjectionMatrix()}camera.lookAt(target)}
 addEventListener('resize',()=>{camera.aspect=innerWidth/innerHeight;camera.updateProjectionMatrix()});
 return {camera,update,enter,leave,scale,focusDoor,get cooking(){return cooking},get cinematic(){return cinematic}};
}
