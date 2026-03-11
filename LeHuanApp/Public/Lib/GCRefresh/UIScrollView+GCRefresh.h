//
//  UIScrollView+GCRefresh.h
//  GCPublic
//
//  Created by apple on 2022/1/22.
//
//  刷新组件

#import <UIKit/UIKit.h>
#import <MJRefresh/MJRefresh.h>

typedef void(^GCRefreshBlock)(void);

@interface UIScrollView (GCRefresh)

/** 请求页数 */
@property (nonatomic, assign) NSInteger  page;

/** 默认请求页数，默认1 */
@property (nonatomic, assign) NSInteger  defaultPagepos;

/** 下一页数据的position */
@property (nonatomic, assign) int64_t    nextPosition;

/** 当没有下一页时，是否隐藏mj_footer，默认YES */
@property (nonatomic, assign) BOOL       hidesFooterWhenNoMoreData;

/** 当没有数据时，是否隐藏mj_footer，默认YES */
@property (nonatomic, assign) BOOL       hidesFooterWhenHasNoData;

/** 设置下拉刷新数据的block回调 */
- (void)attachRefreshHeaderBlock:(GCRefreshBlock)block;

/** 设置上拉加载更多数据的block回调 */
- (void)attachRefreshFooterBlock:(GCRefreshBlock)block;

/*!
 * @brief 请求分页数据成功调用
 *
 * @param hasNext  是否有下一页数据
 */
- (void)refreshSuccessWithHasNextPage:(BOOL)hasNext;

/*!
 * @brief 请求分页数据成功调用
 *
 * @param nextPosition  下一条数据的position，由服务端返回
 *
 * @discussion
 * 使用场景：当服务端不使用Page作为分页参数，而使用下一页的第一条数据的Position作为分页参数时
 * 如果nextPosition > 0， 则认为存在下一页，scrollView会自动保存Position的值
 * 如果nextPosition <= 0，则认为没有下一页
 */
- (void)refreshSuccessWithNextPosition:(int64_t)nextPosition;

/** 请求分页数据失败，需要调用该方法，通知page回滚 */
- (void)refreshFailure;

@end




