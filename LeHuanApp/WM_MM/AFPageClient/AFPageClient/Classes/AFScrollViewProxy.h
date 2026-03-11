//
//  AFScrollViewProxy.h
//  AFPageClient
//
//  Created by apple on 2021/2/25.
//

#import <Foundation/Foundation.h>

@protocol AFScrollViewProxyDelegate <NSObject>

- (UIScrollView *)childScrollViewForCurrentIndex;

- (UIScrollView *)scrollViewForPull;

- (BOOL)isTouchContentInLocation:(CGPoint)location;

@end


@protocol AFFakeScollViewDelegate <NSObject>

@optional
- (void)af_scrollViewWillBeginDragging:(UIScrollView *)scrollView;



- (void)af_scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate;

- (void)af_scrollViewDidEndDecelerating:(UIScrollView *)scrollView;


- (void)af_scrollViewDidScroll:(UIScrollView *)scrollView;

@end

@interface AFScrollViewProxy : UIScrollView

+ (instancetype)proxyWithScrollView:(UIScrollView *)scrollView delegate:(id <AFScrollViewProxyDelegate>)delegate;

@property (nonatomic, weak) id <AFFakeScollViewDelegate>  fakeScrollDelegate;

- (void)reload;

@end







