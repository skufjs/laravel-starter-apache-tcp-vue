<?php

use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Request;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        // Запросы со своего сайта: сессия, cookie и защита от CSRF, как в routes/web.php
        $middleware->statefulApi();

        // Laravel стоит за сайтом и Traefik: от них он узнаёт адрес посетителя, домен и https.
        // Верим только внутренней сети. С '*' у всех посетителей был бы один адрес — Traefik
        $middleware->trustProxies(at: 'PRIVATE_SUBNETS');

        // Страница входа находится на сайте, маршрута login в Laravel нет
        $middleware->redirectGuestsTo('/login');
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->shouldRenderJsonWhen(
            fn (Request $request) => $request->is('api/*') || $request->expectsJson(),
        );
    })->create();
