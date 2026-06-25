
class BBCerberusGame : public BBIosGame{
public:
};

@implementation CerberusView
@end

@implementation CerberusWindow
@end

@implementation CerberusViewController
@end

@implementation CerberusAppDelegate

-(BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary*)launchOptions{

	game=new BBCerberusGame();
    
    try{
    
		bb_std_main( 0,0 );
    	
    }catch(...){
    
		fprintf( stderr, "[Cerberus] Fatal error: uncaught exception during initialization\n" );
		exit( -1 );
    }
    
    if( !game->Delegate() ) exit( 0 );

	//WUD? Can't set this in IB or it breaks 5.1.1?
	//
	//Note: this may trigger drawView, which will invoke initial StartGame, so it needs to be done *after* delegate is set...
	//	
	if( [_window respondsToSelector:@selector(rootViewController)] ){
        _window.rootViewController=viewController;
	}
	
    [_window makeKeyAndVisible];
    
	return YES;
}

@end
