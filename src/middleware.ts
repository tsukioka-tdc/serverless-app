import { compress } from "hono/compress";
import { cors } from "hono/cors";
import { type RequestIdVariables, requestId } from "hono/request-id";

import type { HttpBindings } from "@hono/node-server";
import type { OpenAPIHono } from "@hono/zod-openapi";
import type { Env as DefaultEnv, MiddlewareHandler } from "hono";
import type {
  LambdaContext,
  LambdaEvent,
  ApiGatewayRequestContext,
  ApiGatewayRequestContextV2,
} from "hono/aws-lambda";

import { Logger } from "@/logger.js";

declare module "hono" {
  interface ContextVariableMap {
    logger: Logger<{ requestId: string }>;
  }
}

/* eslint-disable @typescript-eslint/no-empty-object-type */
export type Env = {
  Variables: RequestIdVariables | {};
  Bindings: {
    // Lambda環境下で利用している場合はある、ないときはないため optional
    event?: LambdaEvent;
    lambdaContext?: LambdaContext;
    requestContext?: ApiGatewayRequestContext | ApiGatewayRequestContextV2;
  } & Partial<HttpBindings>; // Node.js環境下で利用している場合はある、ないときはないため optional
} & DefaultEnv;

export const middlewares: MiddlewareHandler<Env>[] = [
  cors({ origin: ["example.com"] }),
  compress(),
  requestId({
    generator: (c) => {
      return (
        // eslint-disable-next-line @typescript-eslint/no-unsafe-member-access
        (c.env?.lambdaContext?.awsRequestId as string | undefined) ??
        crypto.randomUUID()
      );
    },
  }),
  // logging
  async (c, next) => {
    const logger = new Logger(
      {
        type: "pretty",
      },
      { requestId: c.var.requestId },
    );
    c.set("logger", logger);

    // 制約上bodyはloggingしていない
    // 何が来るかわからない部分が大きいため
    logger.info("Request", {
      request: {
        method: c.req.method,
        path: c.req.path,
        query: c.req.query(),
        headers: c.req.header(),
        url: c.req.url,
      },
    });
    const start = Date.now();
    await next();
    const end = Date.now();
    logger.info("Response", {
      response: {
        status: c.res.status,
        headers: Object.fromEntries(Array.from(c.res.headers.entries())),
        elapsedTimeMs: end - start,
      },
    });
  },
];

export type BaseApp = OpenAPIHono<Env>;

export type SetRouting = (app: OpenAPIHono<Env>) => void;
