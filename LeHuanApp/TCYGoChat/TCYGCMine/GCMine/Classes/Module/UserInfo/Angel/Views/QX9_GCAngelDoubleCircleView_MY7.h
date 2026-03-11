//
//  QX9_GCAngelDoubleCircle_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/5/10.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAngelDoubleCircleView_MY7 : UIView


- (void)updateViewWith:(BOOL)hasAngle
           guardianUrl:(NSString *)url
            userImgUrl:(NSString *)userUrl;

- (void)hiddenGuiderUser:(BOOL)hidden;

@end

NS_ASSUME_NONNULL_END
