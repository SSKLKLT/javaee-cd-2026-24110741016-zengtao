package com.shop._3a.service;

import com.shop._3a.model.Post;
import com.shop._3a.model.User;
import com.shop._3a.store.DataStore;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicReference;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;

/**
 * 第 2 次评审补充的并发回归：验证 store 锁对签到、浏览数和并发读写的保护。
 * 每个用例都重新 reset，互不影响。
 */
class ServiceConcurrencyTest {

    private DataStore store;

    @BeforeEach
    void setUp() {
        store = DataStore.getInstance();
        store.reset();
    }

    @Test
    void concurrentSignInFromDifferentServiceInstancesOnlySucceedsOnce() throws Exception {
        User user = new UserService().register("race_signin", "123456", "并发签到");
        int before = store.findUserById(user.getId()).getPoints();

        int threads = 8;
        ExecutorService pool = Executors.newFixedThreadPool(threads);
        CountDownLatch ready = new CountDownLatch(threads);
        CountDownLatch go = new CountDownLatch(1);
        List<Future<Boolean>> results = new ArrayList<>();
        try {
            for (int i = 0; i < threads; i++) {
                results.add(pool.submit(() -> {
                    ready.countDown();
                    go.await(5, TimeUnit.SECONDS);
                    return new PointService().signIn(user.getId());
                }));
            }
            ready.await(5, TimeUnit.SECONDS);
            go.countDown();

            int success = 0;
            for (Future<Boolean> result : results) {
                if (result.get(10, TimeUnit.SECONDS)) {
                    success++;
                }
            }
            assertEquals(1, success);
            assertEquals(before + PointService.BONUS_SIGN_IN,
                    store.findUserById(user.getId()).getPoints());
            long signRecords = store.pointRecordsOf(user.getId()).stream()
                    .filter(r -> "每日签到".equals(r.getReason())).count();
            assertEquals(1, signRecords);
        } finally {
            pool.shutdownNow();
        }
    }

    @Test
    void concurrentViewsAreNotLost() throws Exception {
        long postId = store.allPosts().get(0).getId();
        int before = store.findPost(postId).getViewCount();

        int threads = 8;
        int rounds = 50;
        ExecutorService pool = Executors.newFixedThreadPool(threads);
        CountDownLatch ready = new CountDownLatch(threads);
        CountDownLatch go = new CountDownLatch(1);
        List<Future<?>> futures = new ArrayList<>();
        try {
            for (int t = 0; t < threads; t++) {
                futures.add(pool.submit(() -> {
                    ready.countDown();
                    go.await(5, TimeUnit.SECONDS);
                    PostService postService = new PostService();
                    for (int i = 0; i < rounds; i++) {
                        postService.view(postId);
                    }
                    return null;
                }));
            }
            ready.await(5, TimeUnit.SECONDS);
            go.countDown();
            for (Future<?> future : futures) {
                future.get(15, TimeUnit.SECONDS);
            }
            assertEquals(before + threads * rounds, store.findPost(postId).getViewCount());
        } finally {
            pool.shutdownNow();
        }
    }

    @Test
    void readersAndWritersDoNotThrowConcurrentModification() throws Exception {
        User author = store.findUserByName("zelda_fan");
        long postId = store.allPosts().get(0).getId();
        int initialComments = store.countComments();
        AtomicReference<Throwable> failure = new AtomicReference<>();
        AtomicBoolean writing = new AtomicBoolean(true);
        ExecutorService pool = Executors.newFixedThreadPool(4);
        CountDownLatch start = new CountDownLatch(1);
        try {
            List<Future<?>> readers = new ArrayList<>();
            for (int r = 0; r < 3; r++) {
                readers.add(pool.submit(() -> {
                    try {
                        start.await();
                        while (writing.get()) {
                            store.allComments();
                            store.commentsOf(postId);
                            store.allPosts();
                            store.allUsers();
                            store.pointRecordsOf(author.getId());
                        }
                    } catch (Throwable t) {
                        failure.compareAndSet(null, t);
                    }
                    return null;
                }));
            }
            Future<?> writer = pool.submit(() -> {
                try {
                    start.await();
                    for (int i = 0; i < 800; i++) {
                        store.addComment(author.getId(), postId, "并发评论 " + i);
                    }
                } catch (Throwable t) {
                    failure.compareAndSet(null, t);
                } finally {
                    writing.set(false);
                }
                return null;
            });
            start.countDown();
            writer.get(20, TimeUnit.SECONDS);
            for (Future<?> reader : readers) {
                reader.get(20, TimeUnit.SECONDS);
            }
            assertNull(failure.get());
            assertEquals(initialComments + 800, store.countComments());
            assertEquals(800, store.commentsOf(postId).stream()
                    .filter(c -> c.getContent().startsWith("并发评论 ")).count());
        } finally {
            pool.shutdownNow();
        }
    }
}
