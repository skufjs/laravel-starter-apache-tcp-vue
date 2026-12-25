<?php

namespace App\Http\Controllers;

use Closure;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Redis;
use Throwable;

/** Отвечают ли база и Redis. Если нет — код 503 и подробности в details */
class HealthController extends Controller
{
    public function __invoke(): JsonResponse
    {
        $details = [
            'database' => $this->check(fn () => DB::select('select 1')),
            'redis' => $this->check(fn () => Redis::ping()),
        ];

        $ok = collect($details)->every(fn (array $check) => $check['status'] === 'up');

        return response()->json(
            ['status' => $ok ? 'ok' : 'error', 'details' => $details],
            $ok ? 200 : 503,
        );
    }

    /** @return array{status: string} */
    private function check(Closure $probe): array
    {
        try {
            $probe();

            return ['status' => 'up'];
        } catch (Throwable $e) {
            report($e);

            return ['status' => 'down'];
        }
    }
}
