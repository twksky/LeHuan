//
//  FMacroOC.h
//  LeHuanApp
//
//  Created by twksky on 2024/12/19.
//

#ifndef FMacroOC_h
#define FMacroOC_h


/**
 *  屏幕宽
 */
#define fScreenWidth     [UIScreen mainScreen].bounds.size.width

/**
 *  屏幕高
 */
#define fScreenHeight    [UIScreen mainScreen].bounds.size.height

#define SafeAreaTopHeight ([Global_LH_Windows safeAreaInsets].top+44)
#define SafeAreaTop ([Global_LH_Windows safeAreaInsets].top)
#define SafeAreaBottomHeight ([Global_LH_Windows safeAreaInsets].bottom)

//颜色
#define KHEX(hex) [UIColor colorWithRed:((float)((hex & 0xFF0000) >> 16))/255.0 green:((float)((hex & 0xFF00) >> 8))/255.0 blue:((float)(hex & 0xFF))/255.0 alpha:1.0]



#define weakSelf(type) __weak typeof(type) weak##type = type;
#define strongSelf(type) __strong typeof(type) type = weak##type;



//
#ifdef DEBUG
//    #define LHLog(format, ...) NSLog((@"[%s:%d]%@" format), __PRETTY_FUNCTION__, __LINE__, ##__VA_ARGS__)
    #define LHLog(format, ...) NSLog((@"[%s:%d] " format), __PRETTY_FUNCTION__, __LINE__, ##__VA_ARGS__)
#else
    #define LHLog(format, ...)
#endif


#endif /* FMacroOC_h */

