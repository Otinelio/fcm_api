<?php

namespace App\Services\Auth;

use DateInterval;
use DateTimeImmutable;
use DateTimeInterface;
use Illuminate\Contracts\Cache\Repository;
use Illuminate\Support\Facades\Cache;
use Psr\Cache\CacheItemInterface;
use Psr\Cache\CacheItemPoolInterface;

/**
 * Adaptateur PSR-6 minimal adossé au cache Laravel pour `kreait/firebase-tokens`
 * (`IdTokenVerifier::createWithProjectIdAndCache`), évitant de retélécharger les
 * certificats publics Google à chaque requête OAuth.
 */
final class LaravelPsr6CachePool implements CacheItemPoolInterface
{
    private Repository $store;

    /** @var array<string, CacheItemInterface> */
    private array $deferred = [];

    public function __construct(?Repository $store = null)
    {
        $this->store = $store ?? Cache::store();
    }

    public function getItem(string $key): CacheItemInterface
    {
        if (isset($this->deferred[$key])) {
            return $this->deferred[$key];
        }

        $value = $this->store->get($this->prefix($key));

        return new LaravelPsr6CacheItem($key, $value, $value !== null);
    }

    public function getItems(array $keys = []): iterable
    {
        $items = [];
        foreach ($keys as $key) {
            $items[$key] = $this->getItem($key);
        }

        return $items;
    }

    public function hasItem(string $key): bool
    {
        return isset($this->deferred[$key]) || $this->store->has($this->prefix($key));
    }

    public function clear(): bool
    {
        $this->deferred = [];

        return true;
    }

    public function deleteItem(string $key): bool
    {
        unset($this->deferred[$key]);

        return $this->store->forget($this->prefix($key));
    }

    public function deleteItems(array $keys): bool
    {
        $ok = true;
        foreach ($keys as $key) {
            $ok = $this->deleteItem($key) && $ok;
        }

        return $ok;
    }

    public function save(CacheItemInterface $item): bool
    {
        $ttl = $item instanceof LaravelPsr6CacheItem ? $item->ttl() : 3600;
        if ($ttl === null) {
            return $this->store->forever($this->prefix($item->getKey()), $item->get());
        }
        if ($ttl <= 0) {
            return $this->deleteItem($item->getKey());
        }

        return $this->store->put($this->prefix($item->getKey()), $item->get(), $ttl);
    }

    public function saveDeferred(CacheItemInterface $item): bool
    {
        $this->deferred[$item->getKey()] = $item;

        return true;
    }

    public function commit(): bool
    {
        $ok = true;
        foreach ($this->deferred as $item) {
            $ok = $this->save($item) && $ok;
        }
        $this->deferred = [];

        return $ok;
    }

    private function prefix(string $key): string
    {
        return 'firebase_jwt_psr6:'.$key;
    }
}

final class LaravelPsr6CacheItem implements CacheItemInterface
{
    private ?int $ttlSeconds = 3600;

    public function __construct(
        private readonly string $key,
        private mixed $value,
        private readonly bool $hit,
    ) {
    }

    public function getKey(): string
    {
        return $this->key;
    }

    public function get(): mixed
    {
        return $this->hit ? $this->value : null;
    }

    public function isHit(): bool
    {
        return $this->hit;
    }

    public function set(mixed $value): static
    {
        $this->value = $value;

        return $this;
    }

    public function expiresAt(?DateTimeInterface $expiration): static
    {
        if ($expiration === null) {
            $this->ttlSeconds = null;
        } else {
            $this->ttlSeconds = max(0, $expiration->getTimestamp() - time());
        }

        return $this;
    }

    public function expiresAfter(int|DateInterval|null $time): static
    {
        if ($time === null) {
            $this->ttlSeconds = null;
        } elseif ($time instanceof DateInterval) {
            $now = new DateTimeImmutable();
            $this->ttlSeconds = max(0, $now->add($time)->getTimestamp() - $now->getTimestamp());
        } else {
            $this->ttlSeconds = max(0, $time);
        }

        return $this;
    }

    public function ttl(): ?int
    {
        return $this->ttlSeconds;
    }
}
